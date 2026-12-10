locals {
  # Treat null and "" whitespace the same: "not set"
  catalog = try(trimspace(var.catalog), "")
  schema = try(trimspace(var.schema), "")

  do_grants = local.catalog != "" && local.schema != ""
}

# Service principal (account level)

resource "databricks_service_principal" "this" {
  provider     = databricks.account
  display_name = var.sp_name

  lifecycle {
    precondition {
      condition = (local.catalog == "") == (local.schema == "")
      error_message = "Set both `catalog` and `schema` to grant Unity Catalog access, or leave both unset to skip the grants. Only one of them is set."
    }
  }
}


# OAuth client secret (account level)
# Client ID = the service principal's application_id (see outputs.tf).
# When the secret expires, the next `terraform apply` creates the new one.

resource "databricks_service_principal_secret" "this" {
  provider = databricks.account
  service_principal_id = databricks_service_principal.this.id
  lifetime = "${var.secret_lifetime_days * 24 * 60 * 60}s"
}

# Add the service principal to the workspace as a regular user. It then gets the workspace's default entitlements from the "users" group

resource "databricks_mws_permission_assignment" "workspace" {
  provider = databricks.account
  workspace_id = var.workspace_id
  principal_id = databricks_service_principal.this.id
  permissions = ["USER"]
}

# Optional: explicit workspace entitlements.
#     Requires the workspace profile's identity to be a WORKSPACE ADMIN.
#     Entitlements add up across groups: anything the "users" group has (e.g. unrestricted cluster creation) is still inherited and cannot be removed here.

resource "databricks_entitlements" "this" {
  count = var.manage_entitlements ? 1 : 0
  provider = databricks.workspace

  service_principal_id = databricks_service_principal.this.id

  workspace_access = true
  databricks_sql_access = true
  allow_cluster_create = false
  allow_instance_pool_create = false
  # Consumer access is not granted (left unset).

  depends_on = [databricks_mws_permission_assignment.workspace]
}

# Optional: Unity Catalog read access.
#    databricks_grant is additive: other principals' grants are left alone.
#    The workspace profile's identity needs MANAGE (or ownership) on these.

resource "databricks_grant" "catalog" {
  count = local.do_grants ? 1 : 0
  provider = databricks.workspace

  catalog = local.catalog
  principal = databricks_service_principal.this.application_id
  privileges = ["USE_CATALOG"]

  depends_on = [databricks_mws_permission_assignment.workspace]
}

resource "databricks_grant" "schema" {
  count = local.do_grants ? 1 : 0
  provider = databricks.workspace

  schema = "${local.catalog}.${local.schema}"
  principal = databricks_service_principal.this.application_id
  privileges = ["USE_SCHEMA", "SELECT"] # SELECT here covers every table in the schema

  depends_on = [databricks_mws_permission_assignment.workspace]
}
