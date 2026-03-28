"""
Comprehensive pytest test suite for the Robert Half Snowflake DevOps POC.
All tests are pure file-based — no live API calls.
"""

import re
from pathlib import Path

import yaml

REPO_ROOT = Path(__file__).parent.parent

# ─── helpers ────────────────────────────────────────────────────────────────

def _read(rel: str) -> str:
    return (REPO_ROOT / rel).read_text(encoding="utf-8")


def _exists(rel: str) -> bool:
    return (REPO_ROOT / rel).exists()


# =============================================================================
# 1. FILE / DIRECTORY STRUCTURE
# =============================================================================

def test_root_exists():
    assert REPO_ROOT.is_dir()

def test_github_workflows_dir_exists():
    assert (REPO_ROOT / ".github" / "workflows").is_dir()

def test_ci_yml_exists():
    assert _exists(".github/workflows/ci.yml")

def test_azure_devops_dir_exists():
    assert (REPO_ROOT / "azure-devops").is_dir()

def test_azure_pipelines_yml_exists():
    assert _exists("azure-devops/azure-pipelines.yml")

def test_terraform_dir_exists():
    assert (REPO_ROOT / "terraform").is_dir()

def test_terraform_modules_dir_exists():
    assert (REPO_ROOT / "terraform" / "modules").is_dir()

def test_terraform_snowflake_module_exists():
    assert (REPO_ROOT / "terraform" / "modules" / "snowflake").is_dir()

def test_terraform_keyvault_module_exists():
    assert (REPO_ROOT / "terraform" / "modules" / "azure_keyvault").is_dir()

def test_terraform_private_endpoints_module_exists():
    assert (REPO_ROOT / "terraform" / "modules" / "private_endpoints").is_dir()

def test_terraform_env_dev_exists():
    assert (REPO_ROOT / "terraform" / "environments" / "dev").is_dir()

def test_terraform_env_prod_exists():
    assert (REPO_ROOT / "terraform" / "environments" / "prod").is_dir()

def test_snowflake_module_main_tf_exists():
    assert _exists("terraform/modules/snowflake/main.tf")

def test_snowflake_module_variables_tf_exists():
    assert _exists("terraform/modules/snowflake/variables.tf")

def test_snowflake_module_outputs_tf_exists():
    assert _exists("terraform/modules/snowflake/outputs.tf")

def test_keyvault_module_main_tf_exists():
    assert _exists("terraform/modules/azure_keyvault/main.tf")

def test_private_endpoints_module_main_tf_exists():
    assert _exists("terraform/modules/private_endpoints/main.tf")

def test_dev_env_main_tf_exists():
    assert _exists("terraform/environments/dev/main.tf")

def test_prod_env_main_tf_exists():
    assert _exists("terraform/environments/prod/main.tf")

def test_dbt_dir_exists():
    assert (REPO_ROOT / "dbt").is_dir()

def test_dbt_project_yml_exists():
    assert _exists("dbt/dbt_project.yml")

def test_dbt_profiles_yml_exists():
    assert _exists("dbt/profiles.yml")

def test_dbt_models_staging_dir_exists():
    assert (REPO_ROOT / "dbt" / "models" / "staging").is_dir()

def test_dbt_models_intermediate_dir_exists():
    assert (REPO_ROOT / "dbt" / "models" / "intermediate").is_dir()

def test_dbt_models_marts_dir_exists():
    assert (REPO_ROOT / "dbt" / "models" / "marts").is_dir()

def test_dbt_macros_dir_exists():
    assert (REPO_ROOT / "dbt" / "macros").is_dir()

def test_dbt_tests_dir_exists():
    assert (REPO_ROOT / "dbt" / "tests").is_dir()

def test_flyway_dir_exists():
    assert (REPO_ROOT / "flyway").is_dir()

def test_flyway_sql_dir_exists():
    assert (REPO_ROOT / "flyway" / "sql").is_dir()

def test_flyway_conf_exists():
    assert _exists("flyway/flyway.conf")

def test_flyway_v1_migration_exists():
    assert _exists("flyway/sql/V1__initial_schema.sql")

def test_flyway_v2_migration_exists():
    assert _exists("flyway/sql/V2__add_analytics_tables.sql")

def test_flyway_v3_migration_exists():
    assert _exists("flyway/sql/V3__add_rbac_and_row_access_policies.sql")

def test_scripts_dir_exists():
    assert (REPO_ROOT / "scripts").is_dir()

def test_rbac_setup_sql_exists():
    assert _exists("scripts/rbac_setup.sql")

def test_data_quality_checks_sql_exists():
    assert _exists("scripts/data_quality_checks.sql")

def test_warehouse_monitor_sql_exists():
    assert _exists("scripts/warehouse_monitor.sql")

def test_stg_customers_sql_exists():
    assert _exists("dbt/models/staging/stg_customers.sql")

def test_stg_orders_sql_exists():
    assert _exists("dbt/models/staging/stg_orders.sql")

def test_stg_products_sql_exists():
    assert _exists("dbt/models/staging/stg_products.sql")

def test_staging_schema_yml_exists():
    assert _exists("dbt/models/staging/schema.yml")

def test_marts_schema_yml_exists():
    assert _exists("dbt/models/marts/schema.yml")

def test_fct_orders_sql_exists():
    assert _exists("dbt/models/marts/fct_orders.sql")

def test_dim_customers_sql_exists():
    assert _exists("dbt/models/marts/dim_customers.sql")

def test_int_orders_enriched_sql_exists():
    assert _exists("dbt/models/intermediate/int_orders_enriched.sql")

def test_generate_surrogate_key_macro_exists():
    assert _exists("dbt/macros/generate_surrogate_key.sql")

def test_snowflake_utils_macro_exists():
    assert _exists("dbt/macros/snowflake_utils.sql")

def test_dbt_test_margin_pct_range_exists():
    assert _exists("dbt/tests/test_margin_pct_range.sql")

def test_dbt_test_no_future_dates_exists():
    assert _exists("dbt/tests/test_orders_no_future_dates.sql")


# =============================================================================
# 2. TERRAFORM — SNOWFLAKE MODULE main.tf
# =============================================================================

def test_tf_snowflake_provider_declared():
    content = _read("terraform/modules/snowflake/main.tf")
    assert "Snowflake-Labs/snowflake" in content

def test_tf_snowflake_database_raw_resource():
    content = _read("terraform/modules/snowflake/main.tf")
    assert 'resource "snowflake_database" "raw"' in content

def test_tf_snowflake_database_analytics_resource():
    content = _read("terraform/modules/snowflake/main.tf")
    assert 'resource "snowflake_database" "analytics"' in content

def test_tf_snowflake_database_dev_resource():
    content = _read("terraform/modules/snowflake/main.tf")
    assert 'resource "snowflake_database" "dev"' in content

def test_tf_snowflake_warehouse_etl_resource():
    content = _read("terraform/modules/snowflake/main.tf")
    assert 'resource "snowflake_warehouse" "etl"' in content

def test_tf_snowflake_warehouse_analytics_resource():
    content = _read("terraform/modules/snowflake/main.tf")
    assert 'resource "snowflake_warehouse" "analytics"' in content

def test_tf_snowflake_warehouse_dbt_resource():
    content = _read("terraform/modules/snowflake/main.tf")
    assert 'resource "snowflake_warehouse" "dbt"' in content

def test_tf_auto_suspend_set():
    content = _read("terraform/modules/snowflake/main.tf")
    assert "auto_suspend" in content

def test_tf_auto_resume_set():
    content = _read("terraform/modules/snowflake/main.tf")
    assert "auto_resume" in content

def test_tf_resource_monitor_etl():
    content = _read("terraform/modules/snowflake/main.tf")
    assert 'resource "snowflake_resource_monitor" "etl_monitor"' in content

def test_tf_resource_monitor_analytics():
    content = _read("terraform/modules/snowflake/main.tf")
    assert 'resource "snowflake_resource_monitor" "analytics_monitor"' in content

def test_tf_rbac_roles_declared():
    content = _read("terraform/modules/snowflake/main.tf")
    assert 'resource "snowflake_role"' in content

def test_tf_etl_role_declared():
    content = _read("terraform/modules/snowflake/main.tf")
    assert '"etl_role"' in content

def test_tf_analyst_role_declared():
    content = _read("terraform/modules/snowflake/main.tf")
    assert '"analyst_role"' in content

def test_tf_dbt_role_declared():
    content = _read("terraform/modules/snowflake/main.tf")
    assert '"dbt_role"' in content

def test_tf_database_grants_declared():
    content = _read("terraform/modules/snowflake/main.tf")
    assert 'resource "snowflake_database_grant"' in content

def test_tf_warehouse_grants_declared():
    content = _read("terraform/modules/snowflake/main.tf")
    assert 'resource "snowflake_warehouse_grant"' in content

def test_tf_schema_landing_declared():
    content = _read("terraform/modules/snowflake/main.tf")
    assert '"LANDING"' in content

def test_tf_schema_marts_declared():
    content = _read("terraform/modules/snowflake/main.tf")
    assert '"MARTS"' in content

def test_tf_notify_triggers_set():
    content = _read("terraform/modules/snowflake/main.tf")
    assert "notify_triggers" in content

def test_tf_suspend_trigger_set():
    content = _read("terraform/modules/snowflake/main.tf")
    assert "suspend_trigger" in content


# =============================================================================
# 3. TERRAFORM — SNOWFLAKE MODULE variables.tf
# =============================================================================

def test_tf_var_environment_declared():
    content = _read("terraform/modules/snowflake/variables.tf")
    assert 'variable "environment"' in content

def test_tf_var_environment_validation():
    content = _read("terraform/modules/snowflake/variables.tf")
    assert "validation" in content
    assert "dev" in content and "staging" in content and "prod" in content

def test_tf_var_raw_database_name():
    content = _read("terraform/modules/snowflake/variables.tf")
    assert 'variable "raw_database_name"' in content

def test_tf_var_analytics_database_name():
    content = _read("terraform/modules/snowflake/variables.tf")
    assert 'variable "analytics_database_name"' in content

def test_tf_var_etl_warehouse_size():
    content = _read("terraform/modules/snowflake/variables.tf")
    assert 'variable "etl_warehouse_size"' in content

def test_tf_var_data_retention_days():
    content = _read("terraform/modules/snowflake/variables.tf")
    assert 'variable "data_retention_days"' in content

def test_tf_var_data_retention_validation():
    content = _read("terraform/modules/snowflake/variables.tf")
    assert "data_retention_days >= 0" in content or ">= 0" in content

def test_tf_var_etl_credit_quota():
    content = _read("terraform/modules/snowflake/variables.tf")
    assert 'variable "etl_credit_quota"' in content

def test_tf_var_resource_monitor_notify_users():
    content = _read("terraform/modules/snowflake/variables.tf")
    assert 'variable "resource_monitor_notify_users"' in content

def test_tf_var_list_type_used():
    content = _read("terraform/modules/snowflake/variables.tf")
    assert "list(string)" in content


# =============================================================================
# 4. TERRAFORM — SNOWFLAKE MODULE outputs.tf
# =============================================================================

def test_tf_output_raw_database_name():
    content = _read("terraform/modules/snowflake/outputs.tf")
    assert 'output "raw_database_name"' in content

def test_tf_output_analytics_database_name():
    content = _read("terraform/modules/snowflake/outputs.tf")
    assert 'output "analytics_database_name"' in content

def test_tf_output_etl_warehouse_name():
    content = _read("terraform/modules/snowflake/outputs.tf")
    assert 'output "etl_warehouse_name"' in content

def test_tf_output_etl_role_name():
    content = _read("terraform/modules/snowflake/outputs.tf")
    assert 'output "etl_role_name"' in content

def test_tf_output_dbt_role_name():
    content = _read("terraform/modules/snowflake/outputs.tf")
    assert 'output "dbt_role_name"' in content

def test_tf_output_staging_schema_name():
    content = _read("terraform/modules/snowflake/outputs.tf")
    assert 'output "staging_schema_name"' in content

def test_tf_output_marts_schema_name():
    content = _read("terraform/modules/snowflake/outputs.tf")
    assert 'output "marts_schema_name"' in content


# =============================================================================
# 5. TERRAFORM — DEV ENVIRONMENT
# =============================================================================

def test_tf_dev_required_version():
    content = _read("terraform/environments/dev/main.tf")
    assert 'required_version' in content
    assert ">= 1.6.0" in content

def test_tf_dev_azurerm_backend():
    content = _read("terraform/environments/dev/main.tf")
    assert 'backend "azurerm"' in content

def test_tf_dev_tfstate_key():
    content = _read("terraform/environments/dev/main.tf")
    assert 'dev/terraform.tfstate' in content

def test_tf_dev_snowflake_provider():
    content = _read("terraform/environments/dev/main.tf")
    assert 'provider "snowflake"' in content

def test_tf_dev_azurerm_provider():
    content = _read("terraform/environments/dev/main.tf")
    assert 'provider "azurerm"' in content

def test_tf_dev_keyvault_purge_protection():
    content = _read("terraform/environments/dev/main.tf")
    assert "purge_soft_delete_on_destroy" in content

def test_tf_dev_module_snowflake():
    content = _read("terraform/environments/dev/main.tf")
    assert 'module "snowflake"' in content

def test_tf_dev_module_keyvault():
    content = _read("terraform/environments/dev/main.tf")
    assert 'module "keyvault"' in content

def test_tf_dev_local_environment_tag():
    content = _read("terraform/environments/dev/main.tf")
    assert '"dev"' in content

def test_tf_dev_tags_block():
    content = _read("terraform/environments/dev/main.tf")
    assert "ManagedBy" in content
    assert "Terraform" in content

def test_tf_dev_raw_database_name_set():
    content = _read("terraform/environments/dev/main.tf")
    assert "DEV_RAW_DB" in content

def test_tf_dev_xsmall_warehouse():
    content = _read("terraform/environments/dev/main.tf")
    assert "XSMALL" in content


# =============================================================================
# 6. TERRAFORM — PROD ENVIRONMENT
# =============================================================================

def test_tf_prod_backend_prod_key():
    content = _read("terraform/environments/prod/main.tf")
    assert 'prod/terraform.tfstate' in content

def test_tf_prod_module_private_endpoints():
    content = _read("terraform/environments/prod/main.tf")
    assert 'module "private_endpoints"' in content

def test_tf_prod_criticality_tag():
    content = _read("terraform/environments/prod/main.tf")
    assert "Criticality" in content

def test_tf_prod_medium_warehouse():
    content = _read("terraform/environments/prod/main.tf")
    assert "MEDIUM" in content

def test_tf_prod_higher_retention():
    content = _read("terraform/environments/prod/main.tf")
    assert "14" in content  # 14 days retention for prod


# =============================================================================
# 7. TERRAFORM — AZURE KEY VAULT MODULE
# =============================================================================

def test_tf_kv_azurerm_key_vault_resource():
    content = _read("terraform/modules/azure_keyvault/main.tf")
    assert 'resource "azurerm_key_vault"' in content

def test_tf_kv_soft_delete_retention():
    content = _read("terraform/modules/azure_keyvault/main.tf")
    assert "soft_delete_retention_days" in content

def test_tf_kv_purge_protection_enabled():
    content = _read("terraform/modules/azure_keyvault/main.tf")
    assert "purge_protection_enabled" in content

def test_tf_kv_network_acls_deny():
    content = _read("terraform/modules/azure_keyvault/main.tf")
    assert 'default_action = "Deny"' in content

def test_tf_kv_access_policy_devops():
    content = _read("terraform/modules/azure_keyvault/main.tf")
    assert '"azurerm_key_vault_access_policy" "devops_pipeline"' in content

def test_tf_kv_snowflake_account_secret():
    content = _read("terraform/modules/azure_keyvault/main.tf")
    assert '"snowflake-account"' in content

def test_tf_kv_snowflake_private_key_secret():
    content = _read("terraform/modules/azure_keyvault/main.tf")
    assert '"snowflake-private-key"' in content

def test_tf_kv_diagnostic_setting():
    content = _read("terraform/modules/azure_keyvault/main.tf")
    assert '"azurerm_monitor_diagnostic_setting"' in content

def test_tf_kv_audit_log_category():
    content = _read("terraform/modules/azure_keyvault/main.tf")
    assert '"AuditEvent"' in content


# =============================================================================
# 8. TERRAFORM — PRIVATE ENDPOINTS MODULE
# =============================================================================

def test_tf_pe_snowflake_private_endpoint():
    content = _read("terraform/modules/private_endpoints/main.tf")
    assert '"azurerm_private_endpoint" "snowflake_privatelink"' in content

def test_tf_pe_keyvault_private_endpoint():
    content = _read("terraform/modules/private_endpoints/main.tf")
    assert '"azurerm_private_endpoint" "keyvault"' in content

def test_tf_pe_snowflake_dns_zone():
    content = _read("terraform/modules/private_endpoints/main.tf")
    assert "privatelink.snowflakecomputing.com" in content

def test_tf_pe_keyvault_dns_zone():
    content = _read("terraform/modules/private_endpoints/main.tf")
    assert "privatelink.vaultcore.azure.net" in content

def test_tf_pe_nsg_resource():
    content = _read("terraform/modules/private_endpoints/main.tf")
    assert '"azurerm_network_security_group"' in content

def test_tf_pe_deny_all_outbound_rule():
    content = _read("terraform/modules/private_endpoints/main.tf")
    assert "DenyAllOutbound" in content

def test_tf_pe_allow_snowflake_https():
    content = _read("terraform/modules/private_endpoints/main.tf")
    assert "AllowSnowflakeHTTPS" in content

def test_tf_pe_port_443():
    content = _read("terraform/modules/private_endpoints/main.tf")
    assert '"443"' in content


# =============================================================================
# 9. GITHUB ACTIONS CI WORKFLOW
# =============================================================================

def test_ci_yml_parses_as_valid_yaml():
    content = _read(".github/workflows/ci.yml")
    data = yaml.safe_load(content)
    assert data is not None

def test_ci_workflow_name():
    content = _read(".github/workflows/ci.yml")
    data = yaml.safe_load(content)
    assert "CI" in data.get("name", "")

def test_ci_push_trigger_on_main():
    content = _read(".github/workflows/ci.yml")
    data = yaml.safe_load(content)
    trigger = data.get("on", data.get(True, {}))
    branches = trigger.get("push", {}).get("branches", [])
    assert "main" in branches

def test_ci_push_trigger_on_develop():
    content = _read(".github/workflows/ci.yml")
    data = yaml.safe_load(content)
    trigger = data.get("on", data.get(True, {}))
    branches = trigger.get("push", {}).get("branches", [])
    assert "develop" in branches

def test_ci_pull_request_trigger():
    content = _read(".github/workflows/ci.yml")
    data = yaml.safe_load(content)
    trigger = data.get("on", data.get(True, {}))
    assert "pull_request" in trigger

def test_ci_jobs_lint_exists():
    content = _read(".github/workflows/ci.yml")
    data = yaml.safe_load(content)
    assert "lint" in data.get("jobs", {})

def test_ci_jobs_test_exists():
    content = _read(".github/workflows/ci.yml")
    data = yaml.safe_load(content)
    assert "test" in data.get("jobs", {})

def test_ci_jobs_terraform_validate_exists():
    content = _read(".github/workflows/ci.yml")
    data = yaml.safe_load(content)
    assert "terraform-validate" in data.get("jobs", {})

def test_ci_jobs_security_exists():
    content = _read(".github/workflows/ci.yml")
    data = yaml.safe_load(content)
    assert "security" in data.get("jobs", {})

def test_ci_lint_job_runs_on_ubuntu():
    content = _read(".github/workflows/ci.yml")
    data = yaml.safe_load(content)
    assert data["jobs"]["lint"]["runs-on"] == "ubuntu-latest"

def test_ci_test_job_needs_lint():
    content = _read(".github/workflows/ci.yml")
    data = yaml.safe_load(content)
    needs = data["jobs"]["test"].get("needs", [])
    assert "lint" in needs

def test_ci_security_job_depends_on_test_and_tf_validate():
    content = _read(".github/workflows/ci.yml")
    data = yaml.safe_load(content)
    needs = data["jobs"]["security"].get("needs", [])
    assert "test" in needs
    assert "terraform-validate" in needs

def test_ci_python_version_env():
    content = _read(".github/workflows/ci.yml")
    data = yaml.safe_load(content)
    assert data.get("env", {}).get("PYTHON_VERSION") == "3.11"

def test_ci_terraform_version_env():
    content = _read(".github/workflows/ci.yml")
    data = yaml.safe_load(content)
    assert data.get("env", {}).get("TERRAFORM_VERSION") == "1.7.0"

def test_ci_uses_actions_checkout_v4():
    content = _read(".github/workflows/ci.yml")
    assert "actions/checkout@v4" in content

def test_ci_uses_setup_terraform():
    content = _read(".github/workflows/ci.yml")
    assert "hashicorp/setup-terraform" in content

def test_ci_runs_pytest():
    content = _read(".github/workflows/ci.yml")
    assert "pytest" in content

def test_ci_runs_black():
    content = _read(".github/workflows/ci.yml")
    assert "black" in content

def test_ci_runs_flake8():
    content = _read(".github/workflows/ci.yml")
    assert "flake8" in content

def test_ci_runs_sqlfluff():
    content = _read(".github/workflows/ci.yml")
    assert "sqlfluff" in content

def test_ci_runs_checkov():
    content = _read(".github/workflows/ci.yml")
    assert "checkov" in content.lower() or "bridgecrewio/checkov-action" in content

def test_ci_runs_trivy():
    content = _read(".github/workflows/ci.yml")
    assert "trivy" in content.lower()

def test_ci_detect_secrets_step():
    content = _read(".github/workflows/ci.yml")
    assert "detect-secrets" in content

def test_ci_coverage_report():
    content = _read(".github/workflows/ci.yml")
    assert "cov" in content


# =============================================================================
# 10. AZURE DEVOPS PIPELINE
# =============================================================================

def test_azure_pipeline_parses_as_valid_yaml():
    content = _read("azure-devops/azure-pipelines.yml")
    data = yaml.safe_load(content)
    assert data is not None

def test_azure_pipeline_has_stages():
    content = _read("azure-devops/azure-pipelines.yml")
    data = yaml.safe_load(content)
    assert "stages" in data
    assert len(data["stages"]) >= 3

def test_azure_pipeline_validate_stage():
    content = _read("azure-devops/azure-pipelines.yml")
    data = yaml.safe_load(content)
    stage_names = [s.get("stage") for s in data["stages"]]
    assert "Validate" in stage_names

def test_azure_pipeline_test_stage():
    content = _read("azure-devops/azure-pipelines.yml")
    data = yaml.safe_load(content)
    stage_names = [s.get("stage") for s in data["stages"]]
    assert "Test" in stage_names

def test_azure_pipeline_deploy_dev_stage():
    content = _read("azure-devops/azure-pipelines.yml")
    data = yaml.safe_load(content)
    stage_names = [s.get("stage") for s in data["stages"]]
    assert "DeployDev" in stage_names

def test_azure_pipeline_deploy_prod_stage():
    content = _read("azure-devops/azure-pipelines.yml")
    data = yaml.safe_load(content)
    stage_names = [s.get("stage") for s in data["stages"]]
    assert "DeployProd" in stage_names

def test_azure_pipeline_variables_section():
    content = _read("azure-devops/azure-pipelines.yml")
    data = yaml.safe_load(content)
    assert "variables" in data

def test_azure_pipeline_terraform_version_var():
    content = _read("azure-devops/azure-pipelines.yml")
    assert "TERRAFORM_VERSION" in content
    assert "1.7.0" in content

def test_azure_pipeline_dbt_version_var():
    content = _read("azure-devops/azure-pipelines.yml")
    assert "DBT_VERSION" in content

def test_azure_pipeline_flyway_version_var():
    content = _read("azure-devops/azure-pipelines.yml")
    assert "FLYWAY_VERSION" in content

def test_azure_pipeline_trigger_main():
    content = _read("azure-devops/azure-pipelines.yml")
    assert "main" in content

def test_azure_pipeline_trigger_develop():
    content = _read("azure-devops/azure-pipelines.yml")
    assert "develop" in content

def test_azure_pipeline_deploy_dev_condition():
    content = _read("azure-devops/azure-pipelines.yml")
    assert "refs/heads/develop" in content

def test_azure_pipeline_deploy_prod_condition():
    content = _read("azure-devops/azure-pipelines.yml")
    assert "refs/heads/main" in content

def test_azure_pipeline_checkov_scan():
    content = _read("azure-devops/azure-pipelines.yml")
    assert "checkov" in content.lower()

def test_azure_pipeline_flyway_migrate_dev():
    content = _read("azure-devops/azure-pipelines.yml")
    assert "FlywayMigrateDev" in content

def test_azure_pipeline_dbt_run_dev():
    content = _read("azure-devops/azure-pipelines.yml")
    assert "DBTRunDev" in content

def test_azure_pipeline_data_quality_gate():
    content = _read("azure-devops/azure-pipelines.yml")
    assert "DataQualityGate" in content

def test_azure_pipeline_pytest_run():
    content = _read("azure-devops/azure-pipelines.yml")
    assert "pytest" in content

def test_azure_pipeline_publish_test_results():
    content = _read("azure-devops/azure-pipelines.yml")
    assert "PublishTestResults" in content


# =============================================================================
# 11. FLYWAY SQL MIGRATIONS — NAMING CONVENTIONS
# =============================================================================

def test_flyway_v1_naming_convention():
    p = REPO_ROOT / "flyway" / "sql" / "V1__initial_schema.sql"
    assert re.match(r"V\d+__[\w]+\.sql", p.name)

def test_flyway_v2_naming_convention():
    p = REPO_ROOT / "flyway" / "sql" / "V2__add_analytics_tables.sql"
    assert re.match(r"V\d+__[\w]+\.sql", p.name)

def test_flyway_v3_naming_convention():
    p = REPO_ROOT / "flyway" / "sql" / "V3__add_rbac_and_row_access_policies.sql"
    assert re.match(r"V\d+__[\w]+\.sql", p.name)

def test_flyway_all_migrations_have_double_underscore():
    sql_dir = REPO_ROOT / "flyway" / "sql"
    for f in sql_dir.glob("V*.sql"):
        assert "__" in f.name, f"Migration file {f.name} missing double underscore"

def test_flyway_migrations_have_version_prefix():
    sql_dir = REPO_ROOT / "flyway" / "sql"
    for f in sql_dir.glob("*.sql"):
        assert f.name.startswith("V"), f"SQL file {f.name} must start with V"

def test_flyway_migrations_ordered_no_gaps():
    sql_dir = REPO_ROOT / "flyway" / "sql"
    versions = sorted(
        int(re.match(r"V(\d+)__", f.name).group(1))
        for f in sql_dir.glob("V*.sql")
        if re.match(r"V(\d+)__", f.name)
    )
    assert versions == list(range(1, len(versions) + 1))


# =============================================================================
# 12. FLYWAY SQL — V1 CONTENT
# =============================================================================

def test_v1_creates_orders_table():
    content = _read("flyway/sql/V1__initial_schema.sql")
    assert "CREATE TABLE IF NOT EXISTS" in content
    assert "ORDERS" in content

def test_v1_creates_customers_table():
    content = _read("flyway/sql/V1__initial_schema.sql")
    assert "CUSTOMERS" in content

def test_v1_creates_products_table():
    content = _read("flyway/sql/V1__initial_schema.sql")
    assert "PRODUCTS" in content

def test_v1_primary_key_orders():
    content = _read("flyway/sql/V1__initial_schema.sql")
    assert "PRIMARY KEY" in content
    assert "ORDER_ID" in content

def test_v1_ingestion_timestamp_audit_column():
    content = _read("flyway/sql/V1__initial_schema.sql")
    assert "_INGESTION_TIMESTAMP" in content

def test_v1_timestamp_ntz_type():
    content = _read("flyway/sql/V1__initial_schema.sql")
    assert "TIMESTAMP_NTZ" in content

def test_v1_decimal_type_for_amounts():
    content = _read("flyway/sql/V1__initial_schema.sql")
    assert "DECIMAL" in content

def test_v1_comment_on_tables():
    content = _read("flyway/sql/V1__initial_schema.sql")
    assert "COMMENT ON TABLE" in content


# =============================================================================
# 13. FLYWAY SQL — V2 CONTENT
# =============================================================================

def test_v2_creates_stg_orders_table():
    content = _read("flyway/sql/V2__add_analytics_tables.sql")
    assert "ANALYTICS_DB.STAGING.STG_ORDERS" in content

def test_v2_creates_stg_customers_table():
    content = _read("flyway/sql/V2__add_analytics_tables.sql")
    assert "ANALYTICS_DB.STAGING.STG_CUSTOMERS" in content

def test_v2_creates_dbt_run_log():
    content = _read("flyway/sql/V2__add_analytics_tables.sql")
    assert "DBT_RUN_LOG" in content

def test_v2_creates_data_quality_results():
    content = _read("flyway/sql/V2__add_analytics_tables.sql")
    assert "DATA_QUALITY_RESULTS" in content

def test_v2_cluster_by_clause():
    content = _read("flyway/sql/V2__add_analytics_tables.sql")
    assert "CLUSTER BY" in content

def test_v2_uuid_string_for_pk():
    content = _read("flyway/sql/V2__add_analytics_tables.sql")
    assert "UUID_STRING()" in content


# =============================================================================
# 14. FLYWAY SQL — V3 CONTENT
# =============================================================================

def test_v3_grant_statements():
    content = _read("flyway/sql/V3__add_rbac_and_row_access_policies.sql")
    assert "GRANT" in content

def test_v3_masking_policy_email():
    content = _read("flyway/sql/V3__add_rbac_and_row_access_policies.sql")
    assert "MASKING POLICY" in content
    assert "mask_email" in content

def test_v3_masking_policy_phone():
    content = _read("flyway/sql/V3__add_rbac_and_row_access_policies.sql")
    assert "mask_phone" in content

def test_v3_row_access_policy():
    content = _read("flyway/sql/V3__add_rbac_and_row_access_policies.sql")
    assert "ROW ACCESS POLICY" in content

def test_v3_data_classification_tag():
    content = _read("flyway/sql/V3__add_rbac_and_row_access_policies.sql")
    assert "data_classification" in content

def test_v3_current_role_in_masking():
    content = _read("flyway/sql/V3__add_rbac_and_row_access_policies.sql")
    assert "CURRENT_ROLE()" in content

def test_v3_grants_future_tables():
    content = _read("flyway/sql/V3__add_rbac_and_row_access_policies.sql")
    assert "FUTURE TABLES" in content


# =============================================================================
# 15. FLYWAY CONFIG
# =============================================================================

def test_flyway_conf_jdbc_url():
    content = _read("flyway/flyway.conf")
    assert "flyway.url=jdbc:snowflake://" in content

def test_flyway_conf_schema_history_table():
    content = _read("flyway/flyway.conf")
    assert "flyway.table=FLYWAY_SCHEMA_HISTORY" in content

def test_flyway_conf_locations():
    content = _read("flyway/flyway.conf")
    assert "flyway.locations=filesystem:sql" in content

def test_flyway_conf_sql_migration_prefix():
    content = _read("flyway/flyway.conf")
    assert "flyway.sqlMigrationPrefix=V" in content

def test_flyway_conf_sql_migration_separator():
    content = _read("flyway/flyway.conf")
    assert "flyway.sqlMigrationSeparator=__" in content

def test_flyway_conf_validate_on_migrate():
    content = _read("flyway/flyway.conf")
    assert "flyway.validateOnMigrate=true" in content

def test_flyway_conf_out_of_order_disabled():
    content = _read("flyway/flyway.conf")
    assert "flyway.outOfOrder=false" in content

def test_flyway_conf_encoding_utf8():
    content = _read("flyway/flyway.conf")
    assert "flyway.encoding=UTF-8" in content

def test_flyway_conf_clean_disabled():
    content = _read("flyway/flyway.conf")
    assert "flyway.cleanDisabled" in content

def test_flyway_conf_no_hardcoded_password():
    content = _read("flyway/flyway.conf")
    assert "flyway.password=${" in content


# =============================================================================
# 16. DBT PROJECT YAML
# =============================================================================

def test_dbt_project_yml_parses():
    content = _read("dbt/dbt_project.yml")
    data = yaml.safe_load(content)
    assert data is not None

def test_dbt_project_name():
    content = _read("dbt/dbt_project.yml")
    data = yaml.safe_load(content)
    assert data.get("name") == "roberthalf_snowflake_devops"

def test_dbt_project_version():
    content = _read("dbt/dbt_project.yml")
    data = yaml.safe_load(content)
    assert "version" in data

def test_dbt_project_profile():
    content = _read("dbt/dbt_project.yml")
    data = yaml.safe_load(content)
    assert data.get("profile") == "roberthalf_snowflake_devops"

def test_dbt_staging_materialized_view():
    content = _read("dbt/dbt_project.yml")
    data = yaml.safe_load(content)
    staging = data["models"]["roberthalf_snowflake_devops"]["staging"]
    assert staging.get("+materialized") == "view"

def test_dbt_intermediate_materialized_ephemeral():
    content = _read("dbt/dbt_project.yml")
    data = yaml.safe_load(content)
    intermediate = data["models"]["roberthalf_snowflake_devops"]["intermediate"]
    assert intermediate.get("+materialized") == "ephemeral"

def test_dbt_marts_materialized_table():
    content = _read("dbt/dbt_project.yml")
    data = yaml.safe_load(content)
    marts = data["models"]["roberthalf_snowflake_devops"]["marts"]
    assert marts.get("+materialized") == "table"

def test_dbt_vars_raw_database():
    content = _read("dbt/dbt_project.yml")
    data = yaml.safe_load(content)
    assert "raw_database" in data.get("vars", {})

def test_dbt_vars_start_date():
    content = _read("dbt/dbt_project.yml")
    data = yaml.safe_load(content)
    assert "start_date" in data.get("vars", {})

def test_dbt_on_run_start_query_tag():
    content = _read("dbt/dbt_project.yml")
    assert "QUERY_TAG" in content

def test_dbt_tests_store_failures():
    content = _read("dbt/dbt_project.yml")
    data = yaml.safe_load(content)
    tests_cfg = data.get("tests", {})
    assert tests_cfg.get("+store_failures") is True

def test_dbt_model_paths_set():
    content = _read("dbt/dbt_project.yml")
    data = yaml.safe_load(content)
    assert "model-paths" in data

def test_dbt_macro_paths_set():
    content = _read("dbt/dbt_project.yml")
    data = yaml.safe_load(content)
    assert "macro-paths" in data

def test_dbt_incremental_merge_strategy():
    content = _read("dbt/dbt_project.yml")
    assert "merge" in content


# =============================================================================
# 17. DBT PROFILES
# =============================================================================

def test_dbt_profiles_parses():
    content = _read("dbt/profiles.yml")
    data = yaml.safe_load(content)
    assert data is not None

def test_dbt_profiles_dev_target():
    content = _read("dbt/profiles.yml")
    data = yaml.safe_load(content)
    profile = data.get("roberthalf_snowflake_devops", {})
    assert "dev" in profile.get("outputs", {})

def test_dbt_profiles_staging_target():
    content = _read("dbt/profiles.yml")
    data = yaml.safe_load(content)
    profile = data.get("roberthalf_snowflake_devops", {})
    assert "staging" in profile.get("outputs", {})

def test_dbt_profiles_prod_target():
    content = _read("dbt/profiles.yml")
    data = yaml.safe_load(content)
    profile = data.get("roberthalf_snowflake_devops", {})
    assert "prod" in profile.get("outputs", {})

def test_dbt_profiles_snowflake_type():
    content = _read("dbt/profiles.yml")
    assert "type: snowflake" in content

def test_dbt_profiles_no_hardcoded_credentials():
    content = _read("dbt/profiles.yml")
    # Credentials must come from env_var(), not literal strings
    assert "env_var('SNOWFLAKE_ACCOUNT')" in content

def test_dbt_profiles_private_key_auth():
    content = _read("dbt/profiles.yml")
    assert "private_key_path" in content

def test_dbt_profiles_prod_more_threads():
    content = _read("dbt/profiles.yml")
    data = yaml.safe_load(content)
    prod_threads = data["roberthalf_snowflake_devops"]["outputs"]["prod"]["threads"]
    dev_threads = data["roberthalf_snowflake_devops"]["outputs"]["dev"]["threads"]
    assert prod_threads > dev_threads


# =============================================================================
# 18. DBT STAGING MODELS
# =============================================================================

def test_stg_orders_config_block():
    content = _read("dbt/models/staging/stg_orders.sql")
    assert "config(" in content

def test_stg_orders_materialized_view():
    content = _read("dbt/models/staging/stg_orders.sql")
    assert "materialized='view'" in content

def test_stg_orders_source_reference():
    content = _read("dbt/models/staging/stg_orders.sql")
    assert "source('raw', 'orders')" in content

def test_stg_orders_filters_null_order_id():
    content = _read("dbt/models/staging/stg_orders.sql")
    assert "order_id is not null" in content

def test_stg_orders_filters_negative_amounts():
    content = _read("dbt/models/staging/stg_orders.sql")
    assert "order_total_amount >= 0" in content

def test_stg_orders_type_casting():
    content = _read("dbt/models/staging/stg_orders.sql")
    assert "::varchar" in content or "::date" in content

def test_stg_customers_deduplication():
    content = _read("dbt/models/staging/stg_customers.sql")
    assert "row_number()" in content

def test_stg_customers_partition_by_customer_id():
    content = _read("dbt/models/staging/stg_customers.sql")
    assert "partition by customer_id" in content

def test_stg_customers_lower_email():
    content = _read("dbt/models/staging/stg_customers.sql")
    assert "lower(" in content

def test_stg_customers_upper_country_code():
    content = _read("dbt/models/staging/stg_customers.sql")
    assert "upper(country_code)" in content

def test_staging_schema_yml_parses():
    content = _read("dbt/models/staging/schema.yml")
    data = yaml.safe_load(content)
    assert data is not None

def test_staging_schema_has_sources():
    content = _read("dbt/models/staging/schema.yml")
    data = yaml.safe_load(content)
    assert "sources" in data

def test_staging_schema_raw_source():
    content = _read("dbt/models/staging/schema.yml")
    data = yaml.safe_load(content)
    source_names = [s["name"] for s in data["sources"]]
    assert "raw" in source_names

def test_staging_schema_freshness_config():
    content = _read("dbt/models/staging/schema.yml")
    assert "freshness" in content

def test_staging_schema_not_null_tests():
    content = _read("dbt/models/staging/schema.yml")
    assert "not_null" in content

def test_staging_schema_unique_tests():
    content = _read("dbt/models/staging/schema.yml")
    assert "unique" in content

def test_staging_schema_accepted_values_order_status():
    content = _read("dbt/models/staging/schema.yml")
    assert "accepted_values" in content
    assert "pending" in content


# =============================================================================
# 19. DBT INTERMEDIATE + MARTS MODELS
# =============================================================================

def test_int_orders_enriched_ephemeral():
    content = _read("dbt/models/intermediate/int_orders_enriched.sql")
    assert "materialized='ephemeral'" in content

def test_int_orders_enriched_refs_stg_orders():
    content = _read("dbt/models/intermediate/int_orders_enriched.sql")
    assert "ref('stg_orders')" in content

def test_int_orders_enriched_refs_stg_customers():
    content = _read("dbt/models/intermediate/int_orders_enriched.sql")
    assert "ref('stg_customers')" in content

def test_int_orders_enriched_refs_stg_products():
    content = _read("dbt/models/intermediate/int_orders_enriched.sql")
    assert "ref('stg_products')" in content

def test_int_orders_enriched_margin_calculation():
    content = _read("dbt/models/intermediate/int_orders_enriched.sql")
    assert "margin_pct" in content

def test_int_orders_enriched_order_size_band():
    content = _read("dbt/models/intermediate/int_orders_enriched.sql")
    assert "order_size_band" in content

def test_int_orders_enriched_anomaly_flag():
    content = _read("dbt/models/intermediate/int_orders_enriched.sql")
    assert "is_amount_anomaly" in content

def test_int_orders_enriched_fulfillment_days():
    content = _read("dbt/models/intermediate/int_orders_enriched.sql")
    assert "days_to_ship" in content

def test_fct_orders_incremental():
    content = _read("dbt/models/marts/fct_orders.sql")
    assert "materialized='incremental'" in content

def test_fct_orders_merge_strategy():
    content = _read("dbt/models/marts/fct_orders.sql")
    assert "incremental_strategy='merge'" in content

def test_fct_orders_unique_key_surrogate():
    content = _read("dbt/models/marts/fct_orders.sql")
    assert "unique_key='surrogate_key'" in content

def test_fct_orders_cluster_by():
    content = _read("dbt/models/marts/fct_orders.sql")
    assert "cluster_by=" in content

def test_fct_orders_is_incremental_block():
    content = _read("dbt/models/marts/fct_orders.sql")
    assert "is_incremental()" in content

def test_fct_orders_dbt_utils_surrogate_key():
    content = _read("dbt/models/marts/fct_orders.sql")
    assert "dbt_utils.generate_surrogate_key" in content

def test_fct_orders_refs_int_orders_enriched():
    content = _read("dbt/models/marts/fct_orders.sql")
    assert "ref('int_orders_enriched')" in content

def test_fct_orders_margin_pct_column():
    content = _read("dbt/models/marts/fct_orders.sql")
    assert "margin_pct" in content

def test_dim_customers_materialized_table():
    content = _read("dbt/models/marts/dim_customers.sql")
    assert "materialized='table'" in content

def test_dim_customers_refs_stg_customers():
    content = _read("dbt/models/marts/dim_customers.sql")
    assert "ref('stg_customers')" in content

def test_dim_customers_refs_fct_orders():
    content = _read("dbt/models/marts/dim_customers.sql")
    assert "ref('fct_orders')" in content

def test_dim_customers_value_tier_logic():
    content = _read("dbt/models/marts/dim_customers.sql")
    assert "platinum" in content
    assert "gold" in content
    assert "silver" in content

def test_dim_customers_engagement_status():
    content = _read("dbt/models/marts/dim_customers.sql")
    assert "engagement_status" in content

def test_dim_customers_surrogate_key():
    content = _read("dbt/models/marts/dim_customers.sql")
    assert "dbt_utils.generate_surrogate_key" in content

def test_marts_schema_yml_parses():
    content = _read("dbt/models/marts/schema.yml")
    data = yaml.safe_load(content)
    assert data is not None

def test_marts_schema_fct_orders_defined():
    content = _read("dbt/models/marts/schema.yml")
    data = yaml.safe_load(content)
    model_names = [m["name"] for m in data.get("models", [])]
    assert "fct_orders" in model_names

def test_marts_schema_dim_customers_defined():
    content = _read("dbt/models/marts/schema.yml")
    data = yaml.safe_load(content)
    model_names = [m["name"] for m in data.get("models", [])]
    assert "dim_customers" in model_names

def test_marts_schema_surrogate_key_unique_test():
    content = _read("dbt/models/marts/schema.yml")
    assert "surrogate_key" in content
    assert "unique" in content

def test_marts_schema_value_tier_accepted_values():
    content = _read("dbt/models/marts/schema.yml")
    assert "platinum" in content

def test_marts_schema_engagement_status_accepted_values():
    content = _read("dbt/models/marts/schema.yml")
    assert "active" in content
    assert "churned" in content


# =============================================================================
# 20. DBT MACROS
# =============================================================================

def test_generate_surrogate_key_macro_md5():
    content = _read("dbt/macros/generate_surrogate_key.sql")
    assert "md5(" in content

def test_generate_surrogate_key_null_safe():
    content = _read("dbt/macros/generate_surrogate_key.sql")
    assert "___NULL___" in content or "coalesce" in content

def test_generate_surrogate_key_concat_ws():
    content = _read("dbt/macros/generate_surrogate_key.sql")
    assert "concat_ws(" in content

def test_snowflake_utils_set_query_tag_macro():
    content = _read("dbt/macros/snowflake_utils.sql")
    assert "macro set_query_tag" in content

def test_snowflake_utils_log_dbt_run_metadata():
    content = _read("dbt/macros/snowflake_utils.sql")
    assert "macro log_dbt_run_metadata" in content

def test_snowflake_utils_create_udfs_macro():
    content = _read("dbt/macros/snowflake_utils.sql")
    assert "macro create_udfs" in content

def test_snowflake_utils_clean_phone_udf():
    content = _read("dbt/macros/snowflake_utils.sql")
    assert "clean_phone_number" in content

def test_snowflake_utils_fiscal_quarter_udf():
    content = _read("dbt/macros/snowflake_utils.sql")
    assert "fiscal_quarter" in content

def test_snowflake_utils_alter_session_query_tag():
    content = _read("dbt/macros/snowflake_utils.sql")
    assert "ALTER SESSION SET QUERY_TAG" in content


# =============================================================================
# 21. DBT CUSTOM TESTS
# =============================================================================

def test_dbt_test_margin_pct_references_fct_orders():
    content = _read("dbt/tests/test_margin_pct_range.sql")
    assert "ref('fct_orders')" in content

def test_dbt_test_margin_pct_checks_bounds():
    content = _read("dbt/tests/test_margin_pct_range.sql")
    assert "margin_pct" in content
    assert "-100" in content or "100" in content

def test_dbt_test_no_future_dates_exists_and_not_empty():
    p = REPO_ROOT / "dbt" / "tests" / "test_orders_no_future_dates.sql"
    assert p.stat().st_size > 0

def test_dbt_test_no_future_dates_references_model():
    content = _read("dbt/tests/test_orders_no_future_dates.sql")
    assert "ref(" in content


# =============================================================================
# 22. SCRIPTS — RBAC SETUP SQL
# =============================================================================

def test_rbac_use_securityadmin():
    content = _read("scripts/rbac_setup.sql")
    assert "USE ROLE SECURITYADMIN" in content

def test_rbac_creates_etl_role():
    content = _read("scripts/rbac_setup.sql")
    assert "ETL_ROLE" in content

def test_rbac_creates_dbt_role():
    content = _read("scripts/rbac_setup.sql")
    assert "DBT_ROLE" in content

def test_rbac_creates_analyst_role():
    content = _read("scripts/rbac_setup.sql")
    assert "ANALYST_ROLE" in content

def test_rbac_creates_data_engineer_role():
    content = _read("scripts/rbac_setup.sql")
    assert "DATA_ENGINEER_ROLE" in content

def test_rbac_creates_data_quality_role():
    content = _read("scripts/rbac_setup.sql")
    assert "DATA_QUALITY_ROLE" in content

def test_rbac_role_hierarchy_grant():
    content = _read("scripts/rbac_setup.sql")
    assert "GRANT ROLE" in content

def test_rbac_warehouse_grants():
    content = _read("scripts/rbac_setup.sql")
    assert "GRANT USAGE ON WAREHOUSE" in content

def test_rbac_schema_grants():
    content = _read("scripts/rbac_setup.sql")
    assert "GRANT USAGE ON SCHEMA" in content

def test_rbac_future_table_grants():
    content = _read("scripts/rbac_setup.sql")
    assert "FUTURE TABLES" in content

def test_rbac_show_grants_verification():
    content = _read("scripts/rbac_setup.sql")
    assert "SHOW GRANTS" in content

def test_rbac_uses_env_placeholder():
    content = _read("scripts/rbac_setup.sql")
    assert "${ENVIRONMENT}" in content


# =============================================================================
# 23. SCRIPTS — DATA QUALITY CHECKS SQL
# =============================================================================

def test_dq_null_pk_check():
    content = _read("scripts/data_quality_checks.sql")
    assert "null_pk_orders" in content or "NULL" in content

def test_dq_inserts_into_results_table():
    content = _read("scripts/data_quality_checks.sql")
    assert "INSERT INTO ANALYTICS_DB.MARTS.DATA_QUALITY_RESULTS" in content

def test_dq_duplicate_check():
    content = _read("scripts/data_quality_checks.sql")
    assert "duplicate" in content.lower()

def test_dq_referential_integrity_check():
    content = _read("scripts/data_quality_checks.sql")
    assert "referential_integrity" in content or "LEFT JOIN" in content

def test_dq_negative_amounts_check():
    content = _read("scripts/data_quality_checks.sql")
    assert "negative" in content.lower() or "ORDER_TOTAL_AMOUNT < 0" in content

def test_dq_freshness_check():
    content = _read("scripts/data_quality_checks.sql")
    assert "freshness" in content.lower()

def test_dq_pass_fail_warn_status():
    content = _read("scripts/data_quality_checks.sql")
    assert "'PASS'" in content
    assert "'FAIL'" in content
    assert "'WARN'" in content

def test_dq_pipeline_summary_select():
    content = _read("scripts/data_quality_checks.sql")
    assert "PIPELINE_PASS" in content or "overall_status" in content

def test_dq_ingestion_timestamp_filter():
    content = _read("scripts/data_quality_checks.sql")
    assert "_INGESTION_TIMESTAMP" in content

def test_dq_pipeline_run_id_variable():
    content = _read("scripts/data_quality_checks.sql")
    assert "pipeline_run_id" in content.lower()


# =============================================================================
# 24. SCRIPTS — WAREHOUSE MONITOR SQL
# =============================================================================

def test_wh_monitor_use_sysadmin():
    content = _read("scripts/warehouse_monitor.sql")
    assert "USE ROLE SYSADMIN" in content

def test_wh_monitor_daily_credit_query():
    content = _read("scripts/warehouse_monitor.sql")
    assert "WAREHOUSE_METERING_HISTORY" in content

def test_wh_monitor_queue_depth_analysis():
    content = _read("scripts/warehouse_monitor.sql")
    assert "WAREHOUSE_LOAD_HISTORY" in content

def test_wh_monitor_long_running_queries():
    content = _read("scripts/warehouse_monitor.sql")
    assert "QUERY_HISTORY" in content

def test_wh_monitor_resource_monitor_status():
    content = _read("scripts/warehouse_monitor.sql")
    assert "RESOURCE_MONITORS" in content

def test_wh_monitor_auto_suspend_efficiency():
    content = _read("scripts/warehouse_monitor.sql")
    assert "cloud_pct_of_total" in content or "cloud_usage_flag" in content

def test_wh_monitor_credits_used_column():
    content = _read("scripts/warehouse_monitor.sql")
    assert "credits_used" in content

def test_wh_monitor_dateadd_filter():
    content = _read("scripts/warehouse_monitor.sql")
    assert "dateadd(" in content


# =============================================================================
# 25. CROSS-CUTTING QUALITY CHECKS
# =============================================================================

def test_no_hardcoded_passwords_in_tf_modules():
    for tf_file in (REPO_ROOT / "terraform" / "modules").rglob("*.tf"):
        content = tf_file.read_text(encoding="utf-8")
        # Should not have literal password = "somevalue" (not a variable reference)
        assert not re.search(r'password\s*=\s*"[^"${}]', content), (
            f"{tf_file} may contain a hardcoded password"
        )

def test_all_tf_files_non_empty():
    for tf_file in (REPO_ROOT / "terraform").rglob("*.tf"):
        assert tf_file.stat().st_size > 0, f"{tf_file} is empty"

def test_all_flyway_sql_files_non_empty():
    for sql_file in (REPO_ROOT / "flyway" / "sql").glob("*.sql"):
        assert sql_file.stat().st_size > 0, f"{sql_file} is empty"

def test_all_dbt_model_sql_files_non_empty():
    for sql_file in (REPO_ROOT / "dbt" / "models").rglob("*.sql"):
        assert sql_file.stat().st_size > 0, f"{sql_file} is empty"

def test_all_dbt_models_have_config_block():
    for sql_file in (REPO_ROOT / "dbt" / "models").rglob("*.sql"):
        content = sql_file.read_text(encoding="utf-8")
        assert "config(" in content, f"{sql_file.name} missing config() block"

def test_all_dbt_models_have_final_select():
    for sql_file in (REPO_ROOT / "dbt" / "models").rglob("*.sql"):
        content = sql_file.read_text(encoding="utf-8")
        assert "select * from" in content.lower(), (
            f"{sql_file.name} should end with 'select * from <cte>'"
        )

def test_all_dbt_models_use_ref_not_raw_table():
    """Marts and intermediate models should use ref() not raw table names."""
    for sql_file in (REPO_ROOT / "dbt" / "models" / "marts").rglob("*.sql"):
        content = sql_file.read_text(encoding="utf-8")
        assert "ref(" in content, f"{sql_file.name} should use ref() for dependencies"

def test_all_script_sql_files_have_header_comment():
    for sql_file in (REPO_ROOT / "scripts").glob("*.sql"):
        content = sql_file.read_text(encoding="utf-8")
        assert content.strip().startswith("--"), (
            f"{sql_file.name} should start with a comment header"
        )

def test_no_select_star_in_staging_final_output():
    """Staging models final renamed CTE should use select * from renamed — allowed,
    but the SOURCE CTE must not leak unmapped columns through a bare SELECT *."""
    for sql_file in (REPO_ROOT / "dbt" / "models" / "staging").glob("*.sql"):
        content = sql_file.read_text(encoding="utf-8")
        # At least one aliased column cast should exist
        assert "::" in content or " as " in content.lower(), (
            f"{sql_file.name} does not appear to rename/cast columns"
        )

def test_terraform_env_dev_uses_snowflake_module():
    content = _read("terraform/environments/dev/main.tf")
    assert 'source = "../../modules/snowflake"' in content

def test_terraform_env_prod_uses_snowflake_module():
    content = _read("terraform/environments/prod/main.tf")
    assert 'source = "../../modules/snowflake"' in content

def test_terraform_env_prod_uses_private_endpoints_module():
    content = _read("terraform/environments/prod/main.tf")
    assert 'source = "../../modules/private_endpoints"' in content

def test_dbt_project_incremental_strategy_merge():
    content = _read("dbt/dbt_project.yml")
    assert "incremental_strategy: merge" in content

def test_fct_orders_on_schema_change():
    content = _read("dbt/models/marts/fct_orders.sql")
    assert "on_schema_change" in content

def test_int_orders_enriched_uses_left_join():
    content = _read("dbt/models/intermediate/int_orders_enriched.sql")
    assert "left join" in content.lower()

def test_dim_customers_uses_coalesce_for_null_safety():
    content = _read("dbt/models/marts/dim_customers.sql")
    assert "coalesce(" in content.lower()

def test_v1_if_not_exists_clause():
    content = _read("flyway/sql/V1__initial_schema.sql")
    assert "IF NOT EXISTS" in content

def test_v2_if_not_exists_clause():
    content = _read("flyway/sql/V2__add_analytics_tables.sql")
    assert "IF NOT EXISTS" in content

def test_ci_code_coverage_upload():
    content = _read(".github/workflows/ci.yml")
    assert "codecov" in content.lower() or "coverage" in content.lower()

def test_azure_pipeline_publish_code_coverage():
    content = _read("azure-devops/azure-pipelines.yml")
    assert "PublishCodeCoverageResults" in content

def test_rbac_grants_to_sysadmin_builtin():
    content = _read("scripts/rbac_setup.sql")
    assert "GRANT ROLE" in content and "SYSADMIN" in content

def test_tf_kv_secret_content_type_pem():
    content = _read("terraform/modules/azure_keyvault/main.tf")
    assert "application/x-pem-file" in content

def test_dbt_stg_orders_tags_staging():
    content = _read("dbt/models/staging/stg_orders.sql")
    assert "staging" in content

def test_dbt_fct_orders_tags_finance():
    content = _read("dbt/models/marts/fct_orders.sql")
    assert "finance" in content

def test_dbt_int_orders_enriched_tags_intermediate():
    content = _read("dbt/models/intermediate/int_orders_enriched.sql")
    assert "intermediate" in content

def test_wh_monitor_estimated_cost_calculation():
    content = _read("scripts/warehouse_monitor.sql")
    assert "estimated_cost" in content or "3.0" in content

def test_tf_pe_is_manual_connection_snowflake():
    content = _read("terraform/modules/private_endpoints/main.tf")
    assert "is_manual_connection" in content

def test_generate_surrogate_key_field_list_loop():
    content = _read("dbt/macros/generate_surrogate_key.sql")
    assert "for field in field_list" in content

def test_flyway_conf_placeholders_environment():
    content = _read("flyway/flyway.conf")
    assert "flyway.placeholders.environment" in content

def test_flyway_conf_connect_retries():
    content = _read("flyway/flyway.conf")
    assert "flyway.connectRetries" in content

def test_v3_alter_table_masking_policy():
    content = _read("flyway/sql/V3__add_rbac_and_row_access_policies.sql")
    assert "ALTER TABLE" in content and "SET MASKING POLICY" in content

def test_dbt_profiles_client_session_keep_alive():
    content = _read("dbt/profiles.yml")
    assert "client_session_keep_alive" in content

def test_azure_pipeline_vmimage_ubuntu():
    content = _read("azure-devops/azure-pipelines.yml")
    assert "ubuntu-latest" in content

def test_azure_pipeline_dbt_compile_step():
    content = _read("azure-devops/azure-pipelines.yml")
    assert "dbt compile" in content

def test_azure_pipeline_dbt_test_step():
    content = _read("azure-devops/azure-pipelines.yml")
    assert "dbt test" in content

def test_azure_pipeline_great_expectations():
    content = _read("azure-devops/azure-pipelines.yml")
    assert "great-expectations" in content or "great_expectations" in content

def test_dbt_vars_data_freshness_threshold():
    content = _read("dbt/dbt_project.yml")
    assert "data_freshness_threshold_hours" in content

def test_staging_schema_loaded_at_field():
    content = _read("dbt/models/staging/schema.yml")
    assert "loaded_at_field" in content

def test_staging_schema_error_after_48h():
    content = _read("dbt/models/staging/schema.yml")
    assert "48" in content

def test_v3_allowed_values_for_tag():
    content = _read("flyway/sql/V3__add_rbac_and_row_access_policies.sql")
    assert "ALLOWED_VALUES" in content

def test_tf_snowflake_schema_intermediate():
    content = _read("terraform/modules/snowflake/main.tf")
    assert '"INTERMEDIATE"' in content

def test_tf_snowflake_statement_timeout():
    content = _read("terraform/modules/snowflake/main.tf")
    assert "statement_timeout_in_seconds" in content

def test_tf_snowflake_initially_suspended():
    content = _read("terraform/modules/snowflake/main.tf")
    assert "initially_suspended" in content

def test_fct_orders_order_month_derivation():
    content = _read("dbt/models/marts/fct_orders.sql")
    assert "order_month" in content

def test_fct_orders_dbt_updated_at_audit():
    content = _read("dbt/models/marts/fct_orders.sql")
    assert "dbt_updated_at" in content

def test_dim_customers_lifetime_order_count():
    content = _read("dbt/models/marts/dim_customers.sql")
    assert "lifetime_order_count" in content

def test_dim_customers_engagement_churned():
    content = _read("dbt/models/marts/dim_customers.sql")
    assert "churned" in content
