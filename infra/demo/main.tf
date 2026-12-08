data "azurerm_resource_group" "spoke" {
  name = "rg-alz-spoke-lakeside"
}

data "azurerm_virtual_network" "spoke" {
  name                = "vnet-alz-lakeside"
  resource_group_name = data.azurerm_resource_group.spoke.name
}

locals {
  tags = {
    project     = "azure-landing-zone"
    environment = "demo"
    owner       = var.owner_tag
  }
  deny_public_ip_assignment = "/providers/Microsoft.Management/managementGroups/mg-alz-landingzones/providers/Microsoft.Authorization/policyAssignments/deny-public-ip"
}

# The only public IP in the project belongs to the NAT gateway. The exemption lives
# in this Terraform root, so it disappears together with the demo (see ADR 0010).
resource "azurerm_resource_group_policy_exemption" "demo_nat_ip" {
  name                 = "demo-nat-public-ip"
  display_name         = "Demo: public IP for the NAT gateway"
  description          = "Temporary. Exists only while the demo exists. See ADR 0010."
  resource_group_id    = data.azurerm_resource_group.spoke.id
  policy_assignment_id = local.deny_public_ip_assignment
  exemption_category   = "Waiver"
}

resource "azurerm_public_ip" "nat" {
  name                = "pip-alz-demo-nat"
  location            = data.azurerm_resource_group.spoke.location
  resource_group_name = data.azurerm_resource_group.spoke.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = local.tags

  depends_on = [azurerm_resource_group_policy_exemption.demo_nat_ip]
}

resource "azurerm_nat_gateway" "demo" {
  name                    = "natgw-alz-demo"
  location                = data.azurerm_resource_group.spoke.location
  resource_group_name     = data.azurerm_resource_group.spoke.name
  sku_name                = "Standard"
  idle_timeout_in_minutes = 4
  tags                    = local.tags
}

resource "azurerm_nat_gateway_public_ip_association" "demo" {
  nat_gateway_id       = azurerm_nat_gateway.demo.id
  public_ip_address_id = azurerm_public_ip.nat.id
}

resource "azurerm_network_security_group" "demo" {
  name                = "nsg-alz-lakeside-demo"
  location            = data.azurerm_resource_group.spoke.location
  resource_group_name = data.azurerm_resource_group.spoke.name
  tags                = local.tags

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

# The demo has its own subnet, so destroying the demo never touches the platform's subnet.
resource "azurerm_subnet" "demo" {
  name                            = "snet-demo"
  resource_group_name             = data.azurerm_resource_group.spoke.name
  virtual_network_name            = data.azurerm_virtual_network.spoke.name
  address_prefixes                = ["10.1.1.0/24"]
  default_outbound_access_enabled = false
}

resource "azurerm_subnet_network_security_group_association" "demo" {
  subnet_id                 = azurerm_subnet.demo.id
  network_security_group_id = azurerm_network_security_group.demo.id
}

resource "azurerm_subnet_nat_gateway_association" "demo" {
  subnet_id      = azurerm_subnet.demo.id
  nat_gateway_id = azurerm_nat_gateway.demo.id

  depends_on = [azurerm_nat_gateway_public_ip_association.demo]
}

# The VM is never logged into with SSH (it has no public IP), but Azure requires a key.
resource "tls_private_key" "vm" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "azurerm_network_interface" "demo" {
  name                = "nic-alz-lakeside-demo"
  location            = data.azurerm_resource_group.spoke.location
  resource_group_name = data.azurerm_resource_group.spoke.name
  tags                = local.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.demo.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_linux_virtual_machine" "demo" {
  name                            = "vm-alz-lakeside-demo"
  computer_name                   = "lakeside"
  location                        = data.azurerm_resource_group.spoke.location
  resource_group_name             = data.azurerm_resource_group.spoke.name
  size                            = var.vm_size
  admin_username                  = "azureuser"
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.demo.id]
  custom_data                     = base64encode(templatefile("${path.module}/cloud-init.yaml.tftpl", { owner = var.image_owner }))
  tags                            = local.tags

  admin_ssh_key {
    username   = "azureuser"
    public_key = tls_private_key.vm.public_key_openssh
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
    disk_size_gb         = 64
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  # The VM downloads packages and images at first boot, so outbound access must exist first.
  depends_on = [azurerm_subnet_nat_gateway_association.demo]
}

# Safety net: the VM stops (and stops billing) every day at 20:00 UTC if it is still running.
resource "azurerm_dev_test_global_vm_shutdown_schedule" "demo" {
  virtual_machine_id    = azurerm_linux_virtual_machine.demo.id
  location              = data.azurerm_resource_group.spoke.location
  enabled               = true
  daily_recurrence_time = "2000"
  timezone              = "UTC"

  notification_settings {
    enabled = false
  }
}
