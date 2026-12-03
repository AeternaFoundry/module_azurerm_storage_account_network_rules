variable "storage_account_network_rules" {
  description = <<EOT
Map of storage_account_network_rules, attributes below
Required:
    - default_action
    - storage_account_id
Optional:
    - bypass
    - ip_rules
    - virtual_network_subnet_ids
    - private_link_access (block):
        - endpoint_resource_id (required)
        - endpoint_tenant_id (optional)
EOT

  type = map(object({
    default_action             = string
    storage_account_id         = string
    bypass                     = optional(set(string))
    ip_rules                   = optional(set(string))
    virtual_network_subnet_ids = optional(set(string))
    private_link_access = optional(list(object({
      endpoint_resource_id = string
      endpoint_tenant_id   = optional(string)
    })))
  }))
  validation {
    condition = alltrue([
      for k, v in var.storage_account_network_rules : (
        v.bypass == null || (alltrue([for x in v.bypass : contains(["AzureServices", "Logging", "Metrics", "None"], x)]))
      )
    ])
    error_message = "must be one of: AzureServices, Logging, Metrics, None"
  }
  validation {
    condition = alltrue([
      for k, v in var.storage_account_network_rules : (
        v.ip_rules == null || (alltrue([for x in v.ip_rules : can(regex("^([0-9]{1,3}\\.){3}[0-9]{1,3}(/([0-9]|[1-2][0-9]|30))?$", x))]))
      )
    ])
    error_message = "[from validate.StorageAccountIpRule: must match ^([0-9]{1,3}\\.){3}[0-9]{1,3}(/([0-9]|[1-2][0-9]|30))?$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.storage_account_network_rules : (
        contains(["Allow", "Deny"], v.default_action)
      )
    ])
    error_message = "must be one of: Allow, Deny"
  }
  validation {
    condition = alltrue([
      for k, v in var.storage_account_network_rules : (
        v.private_link_access == null || alltrue([for item in v.private_link_access : (item.endpoint_tenant_id == null || (can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", item.endpoint_tenant_id))))])
      )
    ])
    error_message = "must be a valid UUID"
  }
  # Note: 7 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

