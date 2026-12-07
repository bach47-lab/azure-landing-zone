locals {
  tags_platform = {
    project     = "azure-landing-zone"
    environment = "platform"
    owner       = var.owner_tag
  }
  tags_demo = {
    project     = "azure-landing-zone"
    environment = "demo"
    owner       = var.owner_tag
  }

  hub_cidr          = "10.0.0.0/22"
  hub_shared_cidr   = "10.0.0.0/24"
  spoke_lakeside    = "10.1.0.0/22"
  spoke_lakeside_sn = "10.1.0.0/24"
}

resource "azurerm_resource_group" "hub" {
  name     = "rg-alz-hub"
  location = var.allowed_location
  tags     = local.tags_platform
}

resource "azurerm_resource_group" "spoke_lakeside" {
  name     = "rg-alz-spoke-lakeside"
  location = var.allowed_location
  tags     = local.tags_demo
}

resource "azurerm_network_security_group" "hub_shared" {
  name                = "nsg-alz-hub-shared"
  location            = azurerm_resource_group.hub.location
  resource_group_name = azurerm_resource_group.hub.name
  tags                = local.tags_platform

  security_rule {
    name                       = "deny-internet-inbound"
    priority                   = 4000
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }
}

resource "azurerm_network_security_group" "spoke_lakeside_app" {
  name                = "nsg-alz-lakeside-app"
  location            = azurerm_resource_group.spoke_lakeside.location
  resource_group_name = azurerm_resource_group.spoke_lakeside.name
  tags                = local.tags_demo

  security_rule {
    name                       = "deny-internet-inbound"
    priority                   = 4000
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }
}

resource "azurerm_virtual_network" "hub" {
  name                = "vnet-alz-hub"
  location            = azurerm_resource_group.hub.location
  resource_group_name = azurerm_resource_group.hub.name
  address_space       = [local.hub_cidr]
  tags                = local.tags_platform
}

resource "azurerm_virtual_network" "spoke_lakeside" {
  name                = "vnet-alz-lakeside"
  location            = azurerm_resource_group.spoke_lakeside.location
  resource_group_name = azurerm_resource_group.spoke_lakeside.name
  address_space       = [local.spoke_lakeside]
  tags                = local.tags_demo
}

resource "azurerm_subnet" "hub_shared" {
  name                            = "snet-shared"
  resource_group_name             = azurerm_resource_group.hub.name
  virtual_network_name            = azurerm_virtual_network.hub.name
  address_prefixes                = [local.hub_shared_cidr]
  default_outbound_access_enabled = false
}

resource "azurerm_subnet" "spoke_lakeside_app" {
  name                            = "snet-app"
  resource_group_name             = azurerm_resource_group.spoke_lakeside.name
  virtual_network_name            = azurerm_virtual_network.spoke_lakeside.name
  address_prefixes                = [local.spoke_lakeside_sn]
  default_outbound_access_enabled = false
}

resource "azurerm_subnet_network_security_group_association" "hub_shared" {
  subnet_id                 = azurerm_subnet.hub_shared.id
  network_security_group_id = azurerm_network_security_group.hub_shared.id
}

resource "azurerm_subnet_network_security_group_association" "spoke_lakeside_app" {
  subnet_id                 = azurerm_subnet.spoke_lakeside_app.id
  network_security_group_id = azurerm_network_security_group.spoke_lakeside_app.id
}

# Spokes connect to the hub, never to each other.
resource "azurerm_virtual_network_peering" "hub_to_lakeside" {
  name                         = "peer-hub-to-lakeside"
  resource_group_name          = azurerm_resource_group.hub.name
  virtual_network_name         = azurerm_virtual_network.hub.name
  remote_virtual_network_id    = azurerm_virtual_network.spoke_lakeside.id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
}

resource "azurerm_virtual_network_peering" "lakeside_to_hub" {
  name                         = "peer-lakeside-to-hub"
  resource_group_name          = azurerm_resource_group.spoke_lakeside.name
  virtual_network_name         = azurerm_virtual_network.spoke_lakeside.name
  remote_virtual_network_id    = azurerm_virtual_network.hub.id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
}
