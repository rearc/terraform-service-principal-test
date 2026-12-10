variable "account_profile" {
  description = "Profile in ~/.databrickscfg with host = https://accounts.cloud.databricks.com and account_id."
  type        = string
}

variable "workspace_profile" {
  description = "Profile in ~/.databrickscfg with host = the workspace URL."
  type        = string
}

variable "workspace_id" {
  description = "Numeric workspace ID (from `databricks account workspaces list`)."
  type        = number
}

variable "sp_name" {
  description = "Display name of the new service principal."
  type        = string
}

variable "secret_lifetime_days" {
  description = <<-EOT
    Lifetime of the OAuth client secret, in days. Set this to your internal rotation policy (e.g. 90 or 180). Databricks allows at most 730 days. Changing it later replaces the scret, so consumers must pick up the new one. 
    EOT
    type = number

    validation {
      condition = var.secret_lifetime_days >= 1 && var.secret_lifetime_days <= 730 && floor(var.secret_lifetime_days) == var.secret_lifetime_days
      error_message = "secret_lifetime_days must be a whole number of days between 1 and 730."
    }
}

variable "manage_entitlements" {
  description = "Set workspace access. Needs the workspace profile to be a workspace admin."
  type        = bool
  default     = false
}

variable "create_warehouse" {
  description = "Create a small SQL warehouse and give the service principal CAN_USE. Needs workspace admin or the allow-cluster-create entitlement."
  type        = bool
  default     = false
}

variable "catalog" {
  description = "Catalog to grant USE_CATALOG on. Leave null to skip the Unity Catalog grants."
  type        = string
  default     = null
}

variable "schema" {
  description = "Schema to grant USE_SCHEMA and SELECT on."
  type        = string
  default     = null
}