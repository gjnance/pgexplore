# Configure the Azure provider
# See terraform registry for additional providers
# https://registry.terraform.io/

terraform {
  required_version = ">= 1.1.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0.2"
    }
    tls = {
      source = "hashicorp/tls"
      version = "4.0.4"
    }
  }
  cloud {
    organization = "Nance"
    workspaces {
      name = "pgexplore-dev"
    }
  }
}

provider "azurerm" {
  features {}
}

provider "tls" {
}

resource "azurerm_resource_group" "pgexplore" {
  name     = "pgexplore-resource-group"
  location = "East US"
  tags = {
    Environment = "pgexplore Resource Group"
    Team = "Team Terminix"
  }
}

resource "azurerm_virtual_network" "pgexplore" {
  name                = "pgexplore-vnet"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.pgexplore.location
  resource_group_name = azurerm_resource_group.pgexplore.name
}

resource "azurerm_subnet" "pgexplore" {
  name                 = "vnet-internal"
  resource_group_name  = azurerm_resource_group.pgexplore.name
  virtual_network_name = azurerm_virtual_network.pgexplore.name
  address_prefixes     = ["10.0.10.0/24"]
}

resource "azurerm_subnet" "pgexplore-mysql" {
  name                 = "vnet-mysql"
  resource_group_name  = azurerm_resource_group.pgexplore.name
  virtual_network_name = azurerm_virtual_network.pgexplore.name
  address_prefixes     = ["10.0.20.0/24"]
  service_endpoints    = ["Microsoft.Storage"]

  delegation {
    name = "fs"

    service_delegation {
      name = "Microsoft.DBforMySQL/flexibleServers"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/join/action",
      ]
    }
  }
}

resource "azurerm_network_interface" "pgexplore" {
  name                = "pgexplore-nic"
  location            = azurerm_resource_group.pgexplore.location
  resource_group_name = azurerm_resource_group.pgexplore.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.pgexplore.id
    private_ip_address_allocation = "Static"
    private_ip_address            = "10.0.10.10"
    public_ip_address_id          = azurerm_public_ip.pgexplore.id
  }
}

resource "azurerm_private_dns_zone" "pgexplore" {
  name                = "pgexplore.mysql.database.azure.com"
  resource_group_name = azurerm_resource_group.pgexplore.name
}

resource "azurerm_private_dns_zone_virtual_network_link" "pgexplore" {
  name                  = "pgexplore-vnet-zone.com"
  private_dns_zone_name = azurerm_private_dns_zone.pgexplore.name
  virtual_network_id    = azurerm_virtual_network.pgexplore.id
  resource_group_name   = azurerm_resource_group.pgexplore.name
}

resource "azurerm_public_ip" "pgexplore" {
  name                = "pgexplore-public-ip"
  location            = azurerm_resource_group.pgexplore.location
  resource_group_name = azurerm_resource_group.pgexplore.name

  allocation_method       = "Dynamic"
  idle_timeout_in_minutes = 30
}

# ssh -i ./vm-resources/tf-cloud-init.key adbuser@<public_ip>
resource "azurerm_linux_virtual_machine" "pgexplore" {
  name                = "pgexplore-virtual-machine"
  resource_group_name = azurerm_resource_group.pgexplore.name
  location            = azurerm_resource_group.pgexplore.location
  size                = "Standard_B1s"
  admin_username      = var.vm_admin_username
  disable_password_authentication = true

  network_interface_ids = [
    azurerm_network_interface.pgexplore.id,
  ]

  admin_ssh_key {
    username   = var.vm_admin_username
    public_key = file("${path.module}/vm-resources/tf-cloud-init.pub")
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  custom_data = base64encode(templatefile("${path.module}/vm-resources/adb-setup.sh", {
    MYSQL_HOST = azurerm_mysql_flexible_server.pgexplore.fqdn,
    MYSQL_USER = var.mysql_administrator_login,
    MYSQL_PASS = var.mysql_administrator_login_password
  }))
  
  depends_on = [
    azurerm_private_dns_zone_virtual_network_link.pgexplore,
    azurerm_mysql_flexible_server.pgexplore
  ]
}

resource "azurerm_network_security_group" "pgexplore" {
  name                = "pgexplore-security-group"
  location            = azurerm_resource_group.pgexplore.location
  resource_group_name = azurerm_resource_group.pgexplore.name

  security_rule {
    name                       = "SSH"
    priority                   = 300
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_address_prefix      = "*"
    source_port_range          = "*"
    destination_address_prefix = "*"
    destination_port_range     = "22"
  }
  security_rule {
    name                       = "HTTP"
    priority                   = 320
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_address_prefix      = "*"
    source_port_range          = "*"
    destination_address_prefix = "*"
    destination_port_range     = "80"
  }
}

resource "azurerm_network_interface_security_group_association" "pgexplore" {
  network_interface_id         = azurerm_network_interface.pgexplore.id
  network_security_group_id    = azurerm_network_security_group.pgexplore.id
}

resource "azurerm_mysql_flexible_server" "pgexplore" {
  name                   = "pgexplore-mysql-server"
  resource_group_name    = azurerm_resource_group.pgexplore.name
  location               = azurerm_resource_group.pgexplore.location
  administrator_login    = var.mysql_administrator_login
  administrator_password = var.mysql_administrator_login_password
  backup_retention_days  = 7
  delegated_subnet_id    = azurerm_subnet.pgexplore-mysql.id
  private_dns_zone_id    = azurerm_private_dns_zone.pgexplore.id
  sku_name               = "B_Standard_B1s"
  zone                   = 1

  depends_on = [azurerm_private_dns_zone_virtual_network_link.pgexplore]
}