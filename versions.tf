terraform {
  required_version = ">= 1.5.0"

  required_providers {
    databricks = {
      source = "databricks/databricks"
      version = ">= 1.80.0"
    }
  }
}
# Account level (accounts.cloud.databricks.com): creates the service principal
provider "databricks" {
  alias   = "account"
  profile = var.account_profile
}

# Workspace level: warehouse permissions and Unity Catalog grants.
provider "databricks" {
  alias   = "workspace"
  profile = var.workspace_profile
}