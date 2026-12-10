output "client_id" {
  description = "OAuth client ID (the service principal's application ID)."
  value = databricks_service_principal.this.application_id
}

output "client_secret" {
  description = "OAuth client secret. Shown only with: terraform output -raw client_secret"
  value       = databricks_service_principal_secret.this.secret
  sensitive   = true
}

output "client_secret_expire_time" {
  description = "When the client secret expires (UTC). Rotate before this."
  value = databricks_service_principal_secret.this.expire_time
}