locals {
  do_grants = var.catalog != null && var.schema != null
}

# ---------------------------------------------------------------------------
# 1. Service principal (account level)
# ---------------------------------------------------------------------------
resource "databricks_service_principal" "this" {
  provider     = databricks.account
  display_name = var.sp_name
}

# ---------------------------------------------------------------------------
# 2. OAuth client secret (account level)
#    Client ID = the service principal's application_id (see outputs.tf).
#    Default lifetime is the maximum (2 years); a principal can have up to 5.
# ---------------------------------------------------------------------------
resource "databricks_service_principal_secret" "this" {
  provider = databricks.account
  service_principal_id = databricks_service_principal.this.id
}

# ---------------------------------------------------------------------------
# 3. Add the service principal to the workspace as a regular user.
#    It then gets the workspace's default entitlements from the "users" group
# ---------------------------------------------------------------------------
resource "databricks_mws_permission_assignment" "workspace" {
  provider = databricks.account
  workspace_id = var.workspace_id
  principal_id = databricks_service_principal.this.id
  permissions = ["USER"]
}

# ---------------------------------------------------------------------------
# 3b. Optional: explicit workspace entitlements.
#     Requires the workspace profile's identity to be a WORKSPACE ADMIN.
#     Entitlements add up across groups: anything the "users" group has
#     (e.g. unrestricted cluster creation) is still inherited and cannot be
#     removed here.
# ---------------------------------------------------------------------------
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

# ---------------------------------------------------------------------------
# 4. Optional: small SQL warehouse + CAN_USE for the service principal.
#    databricks_permissions replaces the object's whole access list, so only
#    use it on a warehouse this code creates.
# ---------------------------------------------------------------------------
resource "databricks_sql_endpoint" "this" {
  count    = var.create_warehouse ? 1 : 0
  provider = databricks.workspace

  name = "${var.sp_name}-warehouse"
  cluster_size = "2X-Small"
  auto_stop_mins = 10
  max_num_clusters = 1
  enable_serverless_compute = true
}

resource "databricks_permissions" "warehouse" {
  count = var.create_warehouse ? 1 : 0
  provider = databricks.workspace

  sql_endpoint_id = databricks_sql_endpoint.this[0].id

  access_control {
    service_principal_name = databricks_service_principal.this.application_id
    permission_level = "CAN_USE"
  }

  depends_on = [databricks_mws_permission_assignment.workspace]
}

# ---------------------------------------------------------------------------
# 5. Optional: Unity Catalog read access.
#    databricks_grant is additive: other principals' grants are left alone.
#    The workspace profile's identity needs MANAGE (or ownership) on these.
# ---------------------------------------------------------------------------
resource "databricks_grant" "catalog" {
  count = local.do_grants ? 1 : 0
  provider = databricks.workspace

  catalog = var.catalog
  principal = databricks_service_principal.this.application_id
  privileges = ["USE_CATALOG"]

  depends_on = [databricks_mws_permission_assignment.workspace]
}

resource "databricks_grant" "schema" {
  count = local.do_grants ? 1 : 0
  provider = databricks.workspace

  schema = "${var.catalog}.${var.schema}"
  principal = databricks_service_principal.this.application_id
  privileges = ["USE_SCHEMA", "SELECT"] # SELECT here covers every table in the schema

  depends_on = [databricks_mws_permission_assignment.workspace]
}
