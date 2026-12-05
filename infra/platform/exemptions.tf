# Network Watcher resources are created automatically by Azure in many regions.
# We do not control their region or tags, so they are exempt from the rules that
# they cannot meet. Every exemption is listed here and explained in ADR 0007.
data "azurerm_resource_group" "network_watcher" {
  name = "NetworkWatcherRG"
}

locals {
  exemptable = {
    allowed-locations       = azurerm_management_group_policy_assignment.allowed_locations.id
    req-tag-rg-environment  = azurerm_management_group_policy_assignment.require_tag_rg["environment"].id
    req-tag-rg-owner        = azurerm_management_group_policy_assignment.require_tag_rg["owner"].id
    req-tag-res-environment = azurerm_management_group_policy_assignment.require_tag_resource["environment"].id
    req-tag-res-owner       = azurerm_management_group_policy_assignment.require_tag_resource["owner"].id
  }
}

resource "azurerm_resource_group_policy_exemption" "network_watcher" {
  for_each             = local.exemptable
  name                 = "azure-managed-${each.key}"
  display_name         = "Azure-managed resource group: ${each.key}"
  description          = "Network Watcher resources are created by Azure itself. See ADR 0007."
  resource_group_id    = data.azurerm_resource_group.network_watcher.id
  policy_assignment_id = each.value
  exemption_category   = "Waiver"
}
