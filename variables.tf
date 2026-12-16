variable "mssql_managed_instance_failover_groups" {
  description = <<EOT
Map of mssql_managed_instance_failover_groups, attributes below
Required:
    - location
    - managed_instance_id
    - name
    - partner_managed_instance_id
    - read_write_endpoint_failover_policy (block):
        - grace_minutes (optional)
        - mode (required)
Optional:
    - readonly_endpoint_failover_policy_enabled
    - secondary_type
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    location                                  = string
    managed_instance_id                       = string
    name                                      = string
    partner_managed_instance_id               = string
    readonly_endpoint_failover_policy_enabled = optional(bool)
    secondary_type                            = optional(string)
    read_write_endpoint_failover_policy = object({
      grace_minutes = optional(number)
      mode          = string
    })
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instance_failover_groups : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instance_failover_groups : (
        can(regex("^(/[^/]+/[^/]+)+$", v.partner_managed_instance_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instance_failover_groups : (
        contains(["Automatic", "Manual"], v.read_write_endpoint_failover_policy.mode)
      )
    ])
    error_message = "must be one of: \"Automatic\", \"Manual\""
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instance_failover_groups : (
        v.read_write_endpoint_failover_policy.grace_minutes == null || (v.read_write_endpoint_failover_policy.grace_minutes >= 60)
      )
    ])
    error_message = "must be at least 60"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instance_failover_groups : (
        v.secondary_type == null || (contains(["Geo", "Standby"], v.secondary_type))
      )
    ])
    error_message = "must be one of: \"Geo\", \"Standby\""
  }
  # Note: 2 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

