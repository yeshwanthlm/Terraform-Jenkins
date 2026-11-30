
provider "azurerm" {
  features {}
}

# Resource Group 1
resource "azurerm_resource_group" "rg1" {
  name     = "terraform-vm-rg"
  location = "Central India"
}

# Resource Group 2
resource "azurerm_resource_group" "rg2" {
  name     = "terraform-storage-rg"
  location = "Central India"
}

# Storage Account in Resource Group 2
resource "azurerm_storage_account" "sa" {
  name                     = "tfvmstorage20261130"
  resource_group_name      = azurerm_resource_group.rg2.name
  location                 = azurerm_resource_group.rg2.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}

# Virtual Network in Resource Group 1
resource "azurerm_virtual_network" "vnet" {
  name                = "terraform-vnet"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.rg1.location
  resource_group_name = azurerm_resource_group.rg1.name
}

# Subnet
resource "azurerm_subnet" "subnet" {
  name                 = "terraform-subnet"
  resource_group_name  = azurerm_resource_group.rg1.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.1.0/24"]
}
