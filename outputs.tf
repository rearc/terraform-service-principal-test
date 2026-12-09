output "client_id" {
  description = "OAuth client ID (the service principal's application ID)."
  value       = databricks_service_principal.this.application_id
}

output "client_secret" {
  description = "OAuth client secret. Shown only with: terraform output -raw client_secret"
  value       = databricks_service_principal_secret.this.secret
  sensitive   = true
}

output "warehouse_id" {
  value = var.create_warehouse ? databricks_sql_endpoint.this[0].id : null
}

output "warehouse_http_path" {
  value = var.create_warehouse ? databricks_sql_endpoint.this[0].odbc_params[0].path : null
}