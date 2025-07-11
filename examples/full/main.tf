resource "azurerm_resource_group" "this" {
  name     = "rg-lb-example"
  location = "germanywestcentral"
}

module "vnet" {
  source = "CloudAstro/virtual-network/azurerm"

  name                = "vnet-example"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  address_space       = ["10.20.0.0/24"]
}

module "subnet" {
  source = "CloudAstro/subnet/azurerm"

  name                 = "snet-example"
  resource_group_name  = azurerm_resource_group.this.name
  virtual_network_name = module.vnet.virtual_network.name
  address_prefixes     = ["10.20.0.0/25"]
}

module "network_interface" {
  source = "CloudAstro/network-interface/azurerm"

  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name

  interfaces = {
    nic-example = {
      name = "nic-example"
      ip_configuration = [
        {
          name                          = "ipconfig1"
          private_ip_address_allocation = "Dynamic"
          subnet_id                     = module.subnet.subnet.id
        }
      ]
    }
  }
}

module "public_ip" {
  source = "CloudAstro/public-ip/azurerm"

  name                = "pip-example"
  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location
  allocation_method   = "Static"
}

module "load_balancer_public" {
  source = "../../"

  name                = "lb-example-public"
  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location
  sku                 = "Standard"
  sku_tier            = "Regional"

  frontend_ip_configuration = {
    ipconfig_1 = {
      name                 = "publicFrontend"
      public_ip_address_id = module.public_ip.publicip.id
    }
  }

  # Backend Address Pool(s)
  backend_address_pool = {
    pool_1 = {
      name = "backendPool1"

      network_interface_association = {
        nic1 = {
          network_interface_id  = module.network_interface.interface.nic-example.id
          ip_configuration_name = module.network_interface.interface.nic-example.ip_configuration[0].name
        }
      }
    }

    pool_2 = {
      name               = "backendPool2"
      synchronous_mode   = "Manual"
      virtual_network_id = module.vnet.virtual_network.id

      address = {
        addr1 = {
          ip_address = module.network_interface.interface.nic-example.private_ip_address
          name       = "example"
        }
      }
    }
  }

  rule = {
    lb_port_80 = {
      name                              = "httpRule"
      frontend_ip_configuration_name    = "publicFrontend"
      protocol                          = "Tcp"
      frontend_port                     = 80
      backend_port                      = 80
      backend_address_pool_object_names = ["pool_1"]
      probe_object_name                 = "probe_1"
      enable_floating_ip                = false
      idle_timeout_in_minutes           = 4
      load_distribution                 = "Default"
      enable_tcp_reset                  = false
    }
  }

  probe = {
    probe_1 = {
      name                            = "httpProbe"
      protocol                        = "Http"
      port                            = 80
      request_path                    = "/healthcheck"
      interval_in_seconds             = 5
      number_of_probes_before_removal = 2
    }
  }

  tags = {
    Environment = "Production"
    Owner       = "Your Name"
  }
}
