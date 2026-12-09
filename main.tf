resource "azurerm_mssql_managed_instance_failover_group" "mssql_managed_instance_failover_groups" {
  for_each = var.mssql_managed_instance_failover_groups

  location                                  = each.value.location
  managed_instance_id                       = each.value.managed_instance_id
  name                                      = each.value.name
  partner_managed_instance_id               = each.value.partner_managed_instance_id
  readonly_endpoint_failover_policy_enabled = each.value.readonly_endpoint_failover_policy_enabled
  secondary_type                            = each.value.secondary_type

  read_write_endpoint_failover_policy {
    grace_minutes = each.value.read_write_endpoint_failover_policy.grace_minutes
    mode          = each.value.read_write_endpoint_failover_policy.mode
  }

  dynamic "timeouts" {
    for_each = each.value.timeouts != null ? [each.value.timeouts] : []
    content {
      create = timeouts.value.create
      delete = timeouts.value.delete
      read   = timeouts.value.read
      update = timeouts.value.update
    }
  }
}

