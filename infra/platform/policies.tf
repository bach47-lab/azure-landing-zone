locals {
  policy_builtin = "/providers/Microsoft.Authorization/policyDefinitions"
  required_tags  = toset(["environment", "owner"])
  landing_zones  = azurerm_management_group.level1["landingzones"].id
}

# Resources may only be created in the allowed region (whole tree).
resource "azurerm_management_group_policy_assignment" "allowed_locations" {
  name                 = "allowed-locations"
  display_name         = "ALZ - Allowed locations"
  description          = "Only the approved region may be used. See ADR 0002."
  management_group_id  = azurerm_management_group.root.id
  policy_definition_id = "${local.policy_builtin}/e56962a6-4747-49cd-b67b-bf8b01975c4c"
  enforce              = var.policy_enforce

  parameters = jsonencode({
    listOfAllowedLocations = { value = [var.allowed_location] }
  })
}

# Every resource group must carry the required tags.
resource "azurerm_management_group_policy_assignment" "require_tag_rg" {
  for_each             = local.required_tags
  name                 = "req-tag-rg-${each.key}"
  display_name         = "ALZ - Require tag '${each.key}' on resource groups"
  management_group_id  = local.landing_zones
  policy_definition_id = "${local.policy_builtin}/96670d01-0a4d-4649-9c89-2d3abc0a5025"
  enforce              = var.policy_enforce

  parameters = jsonencode({
    tagName = { value = each.key }
  })
}

# Every resource that supports tags must carry the required tags.
resource "azurerm_management_group_policy_assignment" "require_tag_resource" {
  for_each             = local.required_tags
  name                 = "req-tag-res-${each.key}"
  display_name         = "ALZ - Require tag '${each.key}' on resources"
  management_group_id  = local.landing_zones
  policy_definition_id = "${local.policy_builtin}/871b6d14-10aa-478d-b590-94f262ecfa99"
  enforce              = var.policy_enforce

  parameters = jsonencode({
    tagName = { value = each.key }
  })
}

# No public IP addresses in landing zones. The hub gets an exemption in Stage 4.
resource "azurerm_management_group_policy_assignment" "deny_public_ip" {
  name                 = "deny-public-ip"
  display_name         = "ALZ - Deny public IP addresses"
  description          = "Workloads are reached through the hub firewall, never through a public IP."
  management_group_id  = local.landing_zones
  policy_definition_id = "${local.policy_builtin}/6c112d4e-5bc7-47ae-a041-ea2d9dccd749"
  enforce              = var.policy_enforce

  parameters = jsonencode({
    listOfResourceTypesNotAllowed = { value = ["Microsoft.Network/publicIPAddresses"] }
  })
}

# Subnets without a network security group are reported.
resource "azurerm_management_group_policy_assignment" "subnet_nsg" {
  name                 = "subnet-nsg-audit"
  display_name         = "ALZ - Subnets should have an NSG"
  management_group_id  = local.landing_zones
  policy_definition_id = "${local.policy_builtin}/e71308d3-144b-4262-b144-efdc3cc90517"
  enforce              = var.policy_enforce
}
