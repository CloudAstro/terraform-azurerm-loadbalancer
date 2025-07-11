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

module "load_balancer_internal" {
  source = "../../"

  name                = "lb-example-internal"
  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location
  sku                 = "Standard"
  sku_tier            = "Regional"

  frontend_ip_configuration = {
    ipconfig_1 = {
      name                          = "frontend-ipconfig-internal"
      subnet_id                     = module.subnet.subnet.id
      private_ip_address_version    = "IPv4"
      private_ip_address_allocation = "Dynamic"
    }
  }

  # Backend Address Pool(s) with NIC interface and IP address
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
    lb_port_all = {
      name                              = "allRule"
      frontend_ip_configuration_name    = "frontend-ipconfig-internal"
      protocol                          = "All"
      frontend_port                     = 0
      backend_port                      = 0
      backend_address_pool_object_names = ["pool_1"]
      probe_object_name                 = "probe_1"
      idle_timeout_in_minutes           = 5
      load_distribution                 = "Default"
      disable_outbound_snat             = false
      enable_tcp_reset                  = true
    }
  }

  probe = {
    probe_1 = {
      name                            = "httpProbe"
      protocol                        = "Http"
      port                            = 80
      probe_threshold                 = 1
      request_path                    = "/healthcheck"
      interval_in_seconds             = 15
      number_of_probes_before_removal = 2
    }
  }

  tags = {
    Environment = "Production"
    Owner       = "Your Name"
  }
}
