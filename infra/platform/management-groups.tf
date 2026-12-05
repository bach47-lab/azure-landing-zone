data "azurerm_client_config" "current" {}

locals {
  tenant_root_group = "/providers/Microsoft.Management/managementGroups/${data.azurerm_client_config.current.tenant_id}"

  level1 = {
    platform       = "Platform"
    landingzones   = "Landing Zones"
    sandbox        = "Sandbox"
    decommissioned = "Decommissioned"
  }

  level2 = {
    identity     = { display = "Identity", parent = "platform" }
    management   = { display = "Management", parent = "platform" }
    connectivity = { display = "Connectivity", parent = "platform" }
    corp         = { display = "Corp", parent = "landingzones" }
    online       = { display = "Online", parent = "landingzones" }
  }
}

resource "azurerm_management_group" "root" {
  name                       = "mg-alz"
  display_name               = "ALZ"
  parent_management_group_id = local.tenant_root_group
}

resource "azurerm_management_group" "level1" {
  for_each                   = local.level1
  name                       = "mg-alz-${each.key}"
  display_name               = each.value
  parent_management_group_id = azurerm_management_group.root.id
}

resource "azurerm_management_group" "level2" {
  for_each                   = local.level2
  name                       = "mg-alz-${each.key}"
  display_name               = each.value.display
  parent_management_group_id = azurerm_management_group.level1[each.value.parent].id
}

# The single student subscription lives in Corp (see ADR 0004).
resource "azurerm_management_group_subscription_association" "this" {
  management_group_id = azurerm_management_group.level2["corp"].id
  subscription_id     = "/subscriptions/${data.azurerm_client_config.current.subscription_id}"
}

# Human read access to the tree. In a company this would be an Entra group.
resource "azurerm_role_assignment" "admin_reader" {
  scope                = azurerm_management_group.root.id
  role_definition_name = "Reader"
  principal_id         = var.admin_object_id
  principal_type       = "User"
}
