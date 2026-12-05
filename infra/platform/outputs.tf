output "management_group_ids" {
  description = "IDs of all management groups, by short name."
  value = merge(
    { root = azurerm_management_group.root.id },
    { for k, v in azurerm_management_group.level1 : k => v.id },
    { for k, v in azurerm_management_group.level2 : k => v.id },
  )
}
