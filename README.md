# Robert Half — Snowflake DevOps Platform POC

**Author:** Sai Kiran Goud Variganti
**GitHub:** [saikirangvariganti/roberthalf-snowflake-devops-poc](https://github.com/saikirangvariganti/roberthalf-snowflake-devops-poc)
**Role Target:** Snowflake DevOps Engineer — Robert Half London

---

## Overview

This POC demonstrates a production-grade Snowflake DevOps platform integrating:

| Component | Technology | Purpose |
|---|---|---|
| Infrastructure as Code | Terraform + Snowflake Provider | Databases, schemas, warehouses, RBAC, resource monitors |
| Secret Management | Azure Key Vault + Private Endpoints | Snowflake credentials, key-pair rotation |
| DDL Change Management | Flyway | Versioned SQL migrations (V1, V2, V3) |
| Data Transformations | DBT (dbt-snowflake) | Staging → Intermediate → Marts pipeline |
| CI/CD | Azure DevOps multi-stage pipeline | validate / test / deploy-dev / deploy-prod |
| Data Pipeline App | Python | Key-pair auth, schema drift detection, retry logic |
| Monitoring | Snowflake SQL | Resource monitors, query profiling, data quality gates |

---

## Repository Structure

```
roberthalf-snowflake-devops-poc/
├── terraform/
│   ├── modules/
│   │   ├── snowflake/          # Databases, schemas, warehouses, RBAC
│   │   ├── azure_keyvault/     # Key Vault + access policies + secrets
│   │   └── private_endpoints/  # Snowflake Private Link + Key Vault PE
│   └── environments/
│       ├── dev/                # Dev environment root module
│       └── prod/               # Prod environment root module
│
├── dbt/
│   ├── models/
│   │   ├── staging/            # Views: stg_orders, stg_customers, stg_products
│   │   ├── intermediate/       # Ephemeral: int_orders_enriched
│   │   └── marts/              # Tables: fct_orders, dim_customers
│   ├── tests/                  # Custom SQL tests
│   ├── macros/                 # generate_surrogate_key, snowflake_utils
│   ├── dbt_project.yml
│   └── profiles.yml
│
├── flyway/
│   ├── sql/
│   │   ├── V1__initial_schema.sql          # Raw landing tables
│   │   ├── V2__add_analytics_tables.sql    # Analytics + audit tables
│   │   └── V3__add_rbac_and_row_access_policies.sql  # Grants + masking
│   └── flyway.conf
│
├── azure-devops/
│   └── azure-pipelines.yml     # 4-stage: Validate / Test / Deploy Dev / Deploy Prod
│
├── .github/
│   └── workflows/
│       └── ci.yml              # GitHub Actions: lint, test, security
│
├── scripts/
│   ├── rbac_setup.sql          # Full RBAC role hierarchy setup
│   ├── warehouse_monitor.sql   # Warehouse utilization analysis
│   └── data_quality_checks.sql # Automated DQ gate checks
│
├── app/
│   ├── pipeline.py             # Python data pipeline with key-pair auth
│   └── requirements.txt
│
├── monitoring/
│   ├── resource_monitors.sql   # Credit quota monitors
│   └── query_profiling.sql     # Performance analysis queries
│
└── tests/
    └── test_poc.py             # 85+ pytest tests (no live API calls)
```

---

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                    Azure DevOps Pipeline                     │
│  ┌─────────┐  ┌─────────┐  ┌───────────┐  ┌────────────┐  │
│  │Validate │→ │  Test   │→ │Deploy Dev │→ │Deploy Prod │  │
│  │TF+DBT   │  │Unit+DQ  │  │TF+Flyway  │  │TF+Flyway   │  │
│  │+Flyway  │  │Gate     │  │+DBT Run   │  │+DBT Run    │  │
│  └─────────┘  └─────────┘  └───────────┘  └────────────┘  │
└─────────────────────────────────────────────────────────────┘
           │                              │
           ▼                              ▼
┌──────────────────┐          ┌──────────────────────┐
│  Azure Key Vault │◄─────────│ Terraform Provisioned │
│  ┌─────────────┐ │  VNet    │  Snowflake Resources  │
│  │ SF Account  │ │  Private │  ┌─────────────────┐  │
│  │ SF Username │ │  Link    │  │ RAW_DB.LANDING  │  │
│  │ Private Key │ │          │  │ ANALYTICS_DB    │  │
│  └─────────────┘ │          │  │ Warehouses×3   │  │
│  Private PE      │          │  │ RBAC Roles×5   │  │
└──────────────────┘          │  └─────────────────┘  │
                              └──────────────────────┘
                                         │
                              ┌──────────▼───────────┐
                              │    DBT Pipeline       │
                              │  staging→intermediate │
                              │  →marts (incremental) │
                              └──────────────────────┘
```

---

## Key Features Demonstrated

### 1. Terraform IaC — Snowflake + Azure
- Modular design: `snowflake`, `azure_keyvault`, `private_endpoints` modules
- Environment-specific root modules (`dev/`, `prod/`) with separate state files
- Resource monitors with credit quotas and tiered alerts
- RBAC role hierarchy: sysadmin → etl_role, dbt_role, analyst_role

### 2. Flyway DDL Versioning
- V1: Initial raw landing zone tables with full column typing
- V2: Analytics layer tables + DBT audit log + data quality results table
- V3: RBAC grants, dynamic data masking policies, row access policies, object tags

### 3. DBT Transformation Pipeline
- **Staging:** Views with type casting, deduplication, null filtering
- **Intermediate:** Ephemeral model — business logic, margin calculations, anomaly flagging
- **Marts:** Incremental fact table (merge strategy, clustered) + dimension table
- Custom macros: `generate_surrogate_key`, `set_query_tag`, `create_udfs`
- Schema tests + custom SQL tests

### 4. Azure DevOps Pipeline (4 Stages)
- **Validate:** Terraform lint/validate, Checkov security scan, DBT compile, Flyway validate
- **Test:** Python unit tests, data quality gate checks
- **Deploy Dev:** Terraform apply → Flyway migrate → DBT full refresh
- **Deploy Prod:** Manual gate → Terraform → Flyway → DBT incremental

### 5. Data Quality Gates
- 5 automated DQ checks: null PKs, duplicates, referential integrity, negative amounts, data freshness
- Results persisted to `ANALYTICS_DB.MARTS.DATA_QUALITY_RESULTS`
- Pipeline blocked if any check returns `FAIL` status

---

## Quick Start

### Prerequisites
- Terraform >= 1.6.0
- Python 3.11+
- DBT Snowflake 1.7.0
- Flyway 10.x
- Azure CLI authenticated

### Run Tests (No Cloud Required)
```bash
pip install pytest pyyaml
pytest tests/test_poc.py -v
```

### Deploy Dev Environment
```bash
# 1. Set environment variables
export SNOWFLAKE_ACCOUNT=your-account
export SNOWFLAKE_USER=svc-devops
export TF_VAR_snowflake_account=$SNOWFLAKE_ACCOUNT
# ... (see terraform/environments/dev/variables.tf for full list)

# 2. Terraform init + apply
cd terraform/environments/dev
terraform init
terraform plan
terraform apply

# 3. Flyway migrations
cd ../../../flyway
flyway migrate

# 4. DBT run
cd ../dbt
dbt deps
dbt run --full-refresh
dbt test
```

---

## Data Model

```
RAW_DB.LANDING
  └── ORDERS          ← source fact data
  └── CUSTOMERS       ← source dimension
  └── PRODUCTS        ← source dimension

ANALYTICS_DB.STAGING
  └── STG_ORDERS      ← typed, filtered view
  └── STG_CUSTOMERS   ← deduplicated view
  └── STG_PRODUCTS    ← validated view

ANALYTICS_DB.MARTS
  └── FCT_ORDERS      ← incremental fact (merge, clustered)
  └── DIM_CUSTOMERS   ← type-1 SCD with LTV metrics
  └── DATA_QUALITY_RESULTS  ← DQ gate audit trail
  └── DBT_RUN_LOG     ← dbt invocation audit
```

---

## Security Controls

| Control | Implementation |
|---|---|
| No hardcoded credentials | All secrets via Azure Key Vault + env vars |
| Key-pair authentication | RSA private key, rotated annually |
| Network isolation | Azure Private Link for Snowflake + Key Vault |
| Least-privilege RBAC | Role hierarchy with minimal grants |
| PII masking | Dynamic data masking on email/phone columns |
| Row-level security | Row access policy for country-level segregation |
| Data classification | Snowflake object tags (public/internal/confidential) |
| Audit logging | Key Vault diagnostic settings → Log Analytics |
| Infrastructure scanning | Checkov IaC security checks in CI pipeline |
| Secret scanning | detect-secrets in GitHub Actions |

---

## License

MIT — for demonstration purposes only. Not production-ready without proper secret management configuration.
