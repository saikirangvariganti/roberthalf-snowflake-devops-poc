"""
Snowflake DevOps POC — Data Pipeline Application

Demonstrates key patterns for a production Snowflake data pipeline:
- Key-pair authentication (no password in code)
- Azure Key Vault secret retrieval
- Structured logging with correlation IDs
- Retry logic with exponential backoff
- Schema change detection
- Batch processing with micro-batches

Author: Sai Kiran Goud Variganti
"""

from __future__ import annotations

import json
import logging
import os
import sys
import time
import uuid
from dataclasses import dataclass, field
from datetime import datetime, timezone
from typing import Any, Dict, Iterator, List, Optional

# ─── Logging Setup ─────────────────────────────────────────────────────────

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(name)s correlation_id=%(correlation_id)s %(message)s",
    datefmt="%Y-%m-%dT%H:%M:%S",
)


class CorrelationFilter(logging.Filter):
    """Injects correlation_id into every log record."""

    def __init__(self, correlation_id: str):
        super().__init__()
        self.correlation_id = correlation_id

    def filter(self, record: logging.LogRecord) -> bool:
        record.correlation_id = self.correlation_id
        return True


def get_logger(name: str, correlation_id: str) -> logging.Logger:
    logger = logging.getLogger(name)
    logger.addFilter(CorrelationFilter(correlation_id))
    return logger


# ─── Configuration ─────────────────────────────────────────────────────────

@dataclass
class PipelineConfig:
    """Runtime configuration loaded from environment variables."""

    # Snowflake connection
    snowflake_account: str = field(
        default_factory=lambda: os.environ["SNOWFLAKE_ACCOUNT"]
    )
    snowflake_user: str = field(
        default_factory=lambda: os.environ["SNOWFLAKE_USER"]
    )
    snowflake_private_key_path: str = field(
        default_factory=lambda: os.environ.get("SNOWFLAKE_PRIVATE_KEY_PATH", "")
    )
    snowflake_warehouse: str = field(
        default_factory=lambda: os.environ.get("SNOWFLAKE_WAREHOUSE", "ETL_WH")
    )
    snowflake_database: str = field(
        default_factory=lambda: os.environ.get("SNOWFLAKE_DATABASE", "RAW_DB")
    )
    snowflake_schema: str = field(
        default_factory=lambda: os.environ.get("SNOWFLAKE_SCHEMA", "LANDING")
    )
    snowflake_role: str = field(
        default_factory=lambda: os.environ.get("SNOWFLAKE_ROLE", "ETL_ROLE")
    )

    # Pipeline settings
    batch_size: int = field(
        default_factory=lambda: int(os.environ.get("BATCH_SIZE", "10000"))
    )
    max_retries: int = field(
        default_factory=lambda: int(os.environ.get("MAX_RETRIES", "3"))
    )
    retry_base_delay_seconds: float = 2.0
    environment: str = field(
        default_factory=lambda: os.environ.get("ENVIRONMENT", "dev")
    )

    # Azure Key Vault (optional)
    key_vault_name: str = field(
        default_factory=lambda: os.environ.get("AZURE_KEY_VAULT_NAME", "")
    )


# ─── Retry Decorator ───────────────────────────────────────────────────────

def with_retry(
    max_retries: int = 3,
    base_delay: float = 2.0,
    retriable_exceptions: tuple = (Exception,),
):
    """Decorator that retries a function with exponential backoff."""

    def decorator(func):
        def wrapper(*args, **kwargs):
            last_exc = None
            for attempt in range(max_retries + 1):
                try:
                    return func(*args, **kwargs)
                except retriable_exceptions as exc:
                    last_exc = exc
                    if attempt < max_retries:
                        delay = base_delay * (2 ** attempt)
                        logging.warning(
                            f"{func.__name__} failed (attempt {attempt + 1}/{max_retries + 1}): "
                            f"{exc}. Retrying in {delay:.1f}s..."
                        )
                        time.sleep(delay)
                    else:
                        logging.error(
                            f"{func.__name__} exhausted all {max_retries + 1} attempts."
                        )
            raise last_exc

        return wrapper

    return decorator


# ─── Snowflake Connection Manager ─────────────────────────────────────────

class SnowflakeConnectionManager:
    """
    Manages Snowflake connections with key-pair authentication.

    In a real deployment, the private key is retrieved from Azure Key Vault
    at runtime. This class abstracts that retrieval.
    """

    def __init__(self, config: PipelineConfig, logger: logging.Logger):
        self.config = config
        self.logger = logger
        self._connection = None

    def _load_private_key_bytes(self) -> bytes:
        """Load RSA private key from file or Key Vault."""
        if self.config.key_vault_name:
            self.logger.info(
                f"Loading private key from Azure Key Vault: {self.config.key_vault_name}"
            )
            # In production: use azure-keyvault-secrets SDK
            # from azure.identity import DefaultAzureCredential
            # from azure.keyvault.secrets import SecretClient
            # client = SecretClient(vault_url=..., credential=DefaultAzureCredential())
            # secret = client.get_secret("snowflake-private-key")
            # return secret.value.encode()
            raise NotImplementedError("Key Vault retrieval not implemented in POC dry-run")

        if self.config.snowflake_private_key_path:
            with open(self.config.snowflake_private_key_path, "rb") as f:
                return f.read()

        raise ValueError(
            "No private key source configured. Set SNOWFLAKE_PRIVATE_KEY_PATH "
            "or AZURE_KEY_VAULT_NAME."
        )

    def get_connection_params(self) -> Dict[str, Any]:
        """Build connection parameter dict (without creating live connection)."""
        return {
            "account": self.config.snowflake_account,
            "user": self.config.snowflake_user,
            "warehouse": self.config.snowflake_warehouse,
            "database": self.config.snowflake_database,
            "schema": self.config.snowflake_schema,
            "role": self.config.snowflake_role,
            "authenticator": "externalbrowser",  # overridden by key-pair in real use
            "session_parameters": {
                "QUERY_TAG": f"pipeline_{self.config.environment}",
                "STATEMENT_TIMEOUT_IN_SECONDS": 3600,
            },
        }

    def close(self):
        if self._connection:
            self._connection.close()
            self._connection = None
            self.logger.info("Snowflake connection closed")


# ─── Schema Registry ──────────────────────────────────────────────────────

class SchemaRegistry:
    """
    Tracks column schemas to detect schema drift between pipeline runs.
    Persists schema snapshots to a local JSON file.
    """

    def __init__(self, registry_path: str = ".schema_registry.json"):
        self.registry_path = registry_path
        self._schemas: Dict[str, List[str]] = self._load()

    def _load(self) -> Dict[str, List[str]]:
        if os.path.exists(self.registry_path):
            with open(self.registry_path, "r", encoding="utf-8") as f:
                return json.load(f)
        return {}

    def _save(self):
        with open(self.registry_path, "w", encoding="utf-8") as f:
            json.dump(self._schemas, f, indent=2)

    def register(self, table_name: str, columns: List[str]) -> None:
        self._schemas[table_name] = sorted(columns)
        self._save()

    def detect_drift(self, table_name: str, current_columns: List[str]) -> Dict[str, List[str]]:
        """Returns added/removed columns vs registered schema."""
        if table_name not in self._schemas:
            return {"added": [], "removed": [], "is_new": True}

        registered = set(self._schemas[table_name])
        current = set(current_columns)
        return {
            "added": sorted(current - registered),
            "removed": sorted(registered - current),
            "is_new": False,
        }

    def get(self, table_name: str) -> Optional[List[str]]:
        return self._schemas.get(table_name)


# ─── Batch Generator ──────────────────────────────────────────────────────

def batch_records(
    records: List[Dict[str, Any]], batch_size: int
) -> Iterator[List[Dict[str, Any]]]:
    """Yields successive batches of records."""
    for i in range(0, len(records), batch_size):
        yield records[i : i + batch_size]


# ─── Pipeline Metrics ─────────────────────────────────────────────────────

@dataclass
class PipelineRunMetrics:
    """Tracks runtime metrics for a pipeline execution."""

    run_id: str = field(default_factory=lambda: str(uuid.uuid4()))
    start_time: datetime = field(default_factory=lambda: datetime.now(timezone.utc))
    end_time: Optional[datetime] = None
    records_read: int = 0
    records_written: int = 0
    records_rejected: int = 0
    batches_processed: int = 0
    errors: List[str] = field(default_factory=list)
    schema_drift_detected: bool = False

    @property
    def duration_seconds(self) -> Optional[float]:
        if self.end_time:
            return (self.end_time - self.start_time).total_seconds()
        return None

    @property
    def success_rate(self) -> float:
        total = self.records_read
        if total == 0:
            return 1.0
        return (total - self.records_rejected) / total

    def finalize(self):
        self.end_time = datetime.now(timezone.utc)

    def to_dict(self) -> Dict[str, Any]:
        return {
            "run_id": self.run_id,
            "start_time": self.start_time.isoformat(),
            "end_time": self.end_time.isoformat() if self.end_time else None,
            "duration_seconds": self.duration_seconds,
            "records_read": self.records_read,
            "records_written": self.records_written,
            "records_rejected": self.records_rejected,
            "batches_processed": self.batches_processed,
            "success_rate": round(self.success_rate * 100, 2),
            "schema_drift_detected": self.schema_drift_detected,
            "errors": self.errors,
        }


# ─── Pipeline Orchestrator ────────────────────────────────────────────────

class SnowflakePipeline:
    """
    Orchestrates the end-to-end data pipeline:
    1. Extract records from source (simulated in POC)
    2. Validate schema against registry
    3. Detect schema drift
    4. Batch and load to Snowflake
    5. Emit metrics
    """

    def __init__(self, config: PipelineConfig):
        self.config = config
        self.run_id = str(uuid.uuid4())
        self.logger = get_logger(__name__, self.run_id)
        self.connection_manager = SnowflakeConnectionManager(config, self.logger)
        self.schema_registry = SchemaRegistry()
        self.metrics = PipelineRunMetrics(run_id=self.run_id)

    def extract(self, source_table: str) -> List[Dict[str, Any]]:
        """
        Simulates data extraction from a source system.
        In production, this would query a source database or read from S3/ADLS.
        """
        self.logger.info(f"Extracting records from source table: {source_table}")

        # Simulated records
        sample_records = [
            {
                "ORDER_ID": str(uuid.uuid4()),
                "CUSTOMER_ID": str(uuid.uuid4()),
                "PRODUCT_ID": str(uuid.uuid4()),
                "ORDER_STATUS": "pending",
                "ORDER_CHANNEL": "web",
                "ORDER_TOTAL_AMOUNT": 99.99,
                "CURRENCY_CODE": "GBP",
                "QUANTITY_ORDERED": 1,
                "ORDER_DATE": "2024-01-15",
                "_SOURCE_SYSTEM": "ecommerce-platform",
                "_INGESTION_TIMESTAMP": datetime.now(timezone.utc).isoformat(),
                "_BATCH_ID": self.run_id,
            }
            for _ in range(100)
        ]

        self.metrics.records_read = len(sample_records)
        self.logger.info(f"Extracted {len(sample_records)} records")
        return sample_records

    def validate_schema(
        self, records: List[Dict[str, Any]], table_name: str
    ) -> List[Dict[str, Any]]:
        """Validates records and detects schema drift."""
        if not records:
            return records

        current_columns = list(records[0].keys())
        drift = self.schema_registry.detect_drift(table_name, current_columns)

        if drift.get("is_new"):
            self.logger.info(f"New table detected: {table_name}. Registering schema.")
            self.schema_registry.register(table_name, current_columns)
        elif drift["added"] or drift["removed"]:
            self.metrics.schema_drift_detected = True
            self.logger.warning(
                f"Schema drift detected on {table_name}: "
                f"added={drift['added']}, removed={drift['removed']}"
            )

        return records

    @with_retry(max_retries=3, base_delay=2.0)
    def load_batch(
        self, batch: List[Dict[str, Any]], target_table: str
    ) -> int:
        """
        Loads a batch of records into Snowflake.
        In production: uses snowflake.connector.pandas_tools.write_pandas()
        or a COPY INTO command via internal stage.
        """
        self.logger.info(
            f"Loading batch of {len(batch)} records to {target_table}"
        )
        # Simulate network latency
        time.sleep(0.01)

        # In production:
        # conn = snowflake.connector.connect(**self.connection_manager.get_connection_params())
        # success, nchunks, nrows, _ = write_pandas(conn, df, target_table)

        return len(batch)

    def run(self, source_table: str, target_table: str) -> PipelineRunMetrics:
        """Execute the full pipeline."""
        self.logger.info(
            f"Pipeline starting | source={source_table} target={target_table} "
            f"env={self.config.environment}"
        )

        try:
            # 1. Extract
            records = self.extract(source_table)

            # 2. Validate & drift detect
            records = self.validate_schema(records, target_table)

            # 3. Batch load
            for batch in batch_records(records, self.config.batch_size):
                loaded = self.load_batch(batch, target_table)
                self.metrics.records_written += loaded
                self.metrics.batches_processed += 1

            self.logger.info(
                f"Pipeline completed | "
                f"written={self.metrics.records_written} "
                f"batches={self.metrics.batches_processed}"
            )

        except Exception as exc:
            self.metrics.errors.append(str(exc))
            self.logger.error(f"Pipeline failed: {exc}")
            raise

        finally:
            self.metrics.finalize()
            self.connection_manager.close()
            self.logger.info(
                f"Run metrics: {json.dumps(self.metrics.to_dict(), indent=2)}"
            )

        return self.metrics


# ─── Entry Point ──────────────────────────────────────────────────────────

def main():
    config = PipelineConfig()
    pipeline = SnowflakePipeline(config)
    metrics = pipeline.run(
        source_table="source_orders",
        target_table="RAW_DB.LANDING.ORDERS",
    )

    exit_code = 0 if not metrics.errors else 1
    sys.exit(exit_code)


if __name__ == "__main__":
    main()
