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
  default     = "sp-terraform-test"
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