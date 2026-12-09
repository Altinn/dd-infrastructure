variable "environment" {
  type = string
}
variable "alt_environment" {
  type = string
}
variable "rg_location" {
  type = string
}
variable "rg_name" {
  type = string
}
variable "alt_location" {
  type = string
}
variable "tenant_id" {
  type = string
}
variable "subscription_id" {
  type = string
}
variable "cluster_fqdn" {
  type = string
}
variable "platform_fqdn" {
  type = string
}
variable "maskinporten_fqdn" {
  type = string
}
variable "domstol_fqdn" {
  type = string
}
variable "digdir_altinn3_law_id" {
  type = string
}
variable "support_email" {
  type = string
}
variable "altinn_apps_digdir_kv_name" {
  type = string
}
variable "altinn_apps_digdir_rg_name" {
  type = string
}
variable "github_action_oid" {
  type = string
}
variable "admin_app_user_group_id" {
  type = string
}
variable "static_whitelist" {
  description = "Liste med hardkodede IP-regler"
  type = list(object({
    name     = string
    start_ip = string
    end_ip   = string
    # true: only on the dd database, not the authz database
    dd_only = optional(bool, false)
  }))

  validation {
    condition = alltrue([
      for rule in var.static_whitelist :
      join(".", slice(split(".", rule.start_ip), 0, 3)) == join(".", slice(split(".", rule.end_ip), 0, 3)) &&
      tonumber(split(".", rule.start_ip)[3]) <= tonumber(split(".", rule.end_ip)[3])
    ])
    error_message = "Each static_whitelist range must stay within one /24, with start_ip <= end_ip."
  }
}
variable "fd_sku_name" {
  description = "Front door and WAF sku level"
  type        = string
}
variable "authz_custom_domain" {
  description = "custom domene for authz"
  type        = string
}
variable "entraid_admin_group_object_id" {
  description = "Object ID of the existing admin group in Entra ID"
  type        = string
}
variable "entraid_read_group_object_id" {
  description = "Object ID of the existing read group in Entra ID"
  type        = string
}
variable "entraid_app_name_suffix" {
  description = "Suffix for the Entra ID app name (will be prefixed with prefix-dd-{environment}-)"
  type        = string
  default     = "entraid-app"
}
variable "entraid_app_name_prefix" {
  description = "Prefix for the Entra ID app name"
  type        = string
  default     = "digdir-dd"
}
variable "entraid_app_description" {
  description = "Description for the Entra ID application"
  type        = string
  default     = "Application with Admin and Read roles for digital estate management"
}
variable "entraid_spa_redirect_uri_localhost" {
  description = "Localhost redirect URI for SPA authentication (development)"
  type        = string
  default     = "http://localhost:3000/redirect"
}
variable "entraid_spa_redirect_uri_production" {
  description = "Production redirect URI for SPA authentication"
  type        = string
  default     = "https://your-app-domain.com/redirect"
}
variable "secret_rotation_version" {
  description = "Bump to generate and apply new Postgres passwords (write-only arguments)."
  type        = number
  default     = 1
}

variable "authz_plan_sku" {
  description = "SKU of the authz App Service plan, which the test app shares. Deployment slots need Standard (S1) or higher."
  type        = string
}
variable "authz_staging_slot" {
  description = "Whether the authz app has a staging slot to deploy to and swap. Needs authz_plan_sku Standard or higher."
  type        = bool
}
