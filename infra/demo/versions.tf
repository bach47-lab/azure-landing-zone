terraform {
  required_version = ">= 1.9"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
  }

  backend "azurerm" {
    use_azuread_auth = true
    key              = "demo.tfstate"
  }
}

provider "azurerm" {
  features {}
  resource_provider_registrations = "none"
}
