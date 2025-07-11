resource "azurerm_lb" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location
  edge_zone           = var.edge_zone
  sku                 = var.sku
  sku_tier            = var.sku_tier
  tags                = var.tags

  dynamic "frontend_ip_configuration" {
    for_each = var.frontend_ip_configuration != null ? var.frontend_ip_configuration : {}

    content {
      name                                               = frontend_ip_configuration.value.name
      zones                                              = frontend_ip_configuration.value.zones
      subnet_id                                          = frontend_ip_configuration.value.subnet_id
      gateway_load_balancer_frontend_ip_configuration_id = frontend_ip_configuration.value.gateway_load_balancer_frontend_ip_configuration_id
      private_ip_address                                 = frontend_ip_configuration.value.private_ip_address
      private_ip_address_allocation                      = frontend_ip_configuration.value.private_ip_address_allocation
      private_ip_address_version                         = frontend_ip_configuration.value.private_ip_address_version
      public_ip_address_id                               = frontend_ip_configuration.value.public_ip_address_id
      public_ip_prefix_id                                = frontend_ip_configuration.value.public_ip_prefix_id
    }
  }

  dynamic "timeouts" {
    for_each = var.timeouts != null ? [var.timeouts] : []

    content {
      create = timeouts.value.create
      read   = timeouts.value.read
      update = timeouts.value.update
      delete = timeouts.value.delete
    }
  }
}

resource "azurerm_lb_backend_address_pool" "this" {
  for_each = var.backend_address_pool != null ? var.backend_address_pool : {}

  name               = each.value.name
  loadbalancer_id    = azurerm_lb.this.id
  synchronous_mode   = each.value.synchronous_mode
  virtual_network_id = each.value.virtual_network_id

  dynamic "tunnel_interface" {
    for_each = each.value.tunnel_interfaces != null ? each.value.tunnel_interfaces : {}

    content {
      identifier = tunnel_interface.value.identifier
      type       = tunnel_interface.value.type
      port       = tunnel_interface.value.port
      protocol   = tunnel_interface.value.protocol

    }
  }

  dynamic "timeouts" {
    for_each = each.value.timeouts != null ? [each.value.timeouts] : []

    content {
      create = timeouts.value.create
      read   = timeouts.value.read
      update = timeouts.value.update
      delete = timeouts.value.delete
    }
  }
}

resource "azurerm_lb_backend_address_pool_address" "this" {
  for_each = local.address != null ? local.address : {}

  backend_address_pool_id             = azurerm_lb_backend_address_pool.this[each.value.parent_key].id
  ip_address                          = each.value.ip_address
  name                                = each.value.name
  virtual_network_id                  = each.value.virtual_network_id
  backend_address_ip_configuration_id = each.value.backend_address_ip_configuration_id
}

resource "azurerm_network_interface_backend_address_pool_association" "this" {
  for_each = local.network_interface_association != null ? local.network_interface_association : {}

  network_interface_id    = each.value.network_interface_id
  ip_configuration_name   = each.value.ip_configuration_name
  backend_address_pool_id = azurerm_lb_backend_address_pool.this[each.value.parent_key].id

}

resource "azurerm_lb_rule" "this" {
  for_each = var.rule != null ? var.rule : {}

  name                           = each.value.name
  loadbalancer_id                = azurerm_lb.this.id
  frontend_ip_configuration_name = each.value.frontend_ip_configuration_name
  protocol                       = each.value.protocol
  frontend_port                  = each.value.frontend_port
  backend_port                   = each.value.backend_port
  backend_address_pool_ids       = each.value.backend_address_pool_object_names != null && length(each.value.backend_address_pool_object_names) > 0 ? [for x in each.value.backend_address_pool_object_names : azurerm_lb_backend_address_pool.this[x].id] : null
  probe_id                       = each.value.probe_object_name != null ? azurerm_lb_probe.this[each.value.probe_object_name].id : each.value.probe_resource_id
  enable_floating_ip             = each.value.enable_floating_ip
  idle_timeout_in_minutes        = each.value.idle_timeout_in_minutes
  load_distribution              = each.value.load_distribution
  disable_outbound_snat          = each.value.disable_outbound_snat
  enable_tcp_reset               = each.value.enable_tcp_reset
}

# To create an outbound rule, the load balancer SKU must be standard and the frontend IP configuration must have at least one public IP address.
resource "azurerm_lb_outbound_rule" "this" {
  for_each = var.outbound_rule != null ? var.outbound_rule : {}

  name                     = each.value.name
  loadbalancer_id          = azurerm_lb.this.id
  backend_address_pool_id  = azurerm_lb_backend_address_pool.this[each.value.backend_address_pool_object_name].id
  protocol                 = each.value.protocol
  enable_tcp_reset         = each.value.enable_tcp_reset
  allocated_outbound_ports = each.value.allocated_outbound_ports
  idle_timeout_in_minutes  = each.value.idle_timeout_in_minutes

  dynamic "frontend_ip_configuration" {
    for_each = each.value.frontend_ip_configurations

    content {
      name = frontend_ip_configuration.value.name
    }
  }
}

resource "azurerm_lb_probe" "this" {
  for_each = var.probe != null ? var.probe : {}

  name                = each.value.name
  loadbalancer_id     = azurerm_lb.this.id
  protocol            = each.value.protocol
  port                = each.value.port
  probe_threshold     = each.value.probe_threshold
  request_path        = (each.value.protocol == "Http" || each.value.protocol == "Https") ? each.value.request_path : null
  interval_in_seconds = each.value.interval_in_seconds
  number_of_probes    = each.value.number_of_probes_before_removal

  dynamic "timeouts" {
    for_each = each.value.timeouts != null ? [each.value.timeouts] : []
    content {
      create = timeouts.value.create
      read   = timeouts.value.read
      update = timeouts.value.update
      delete = timeouts.value.delete
    }
  }
}

resource "azurerm_lb_nat_rule" "this" {
  for_each = var.nat_rule != null ? var.nat_rule : {}

  name                           = each.value.name
  resource_group_name            = var.resource_group_name
  loadbalancer_id                = azurerm_lb.this.id
  frontend_ip_configuration_name = each.value.frontend_ip_configuration_name
  protocol                       = each.value.protocol
  frontend_port                  = each.value.frontend_port
  backend_port                   = each.value.backend_port
  frontend_port_start            = each.value.frontend_port_start
  frontend_port_end              = each.value.frontend_port_end
  backend_address_pool_id        = each.value.backend_address_pool_object_name != null ? azurerm_lb_backend_address_pool.this[each.value.backend_address_pool_object_name].id : null
  idle_timeout_in_minutes        = each.value.idle_timeout_in_minutes
  enable_floating_ip             = each.value.enable_floating_ip
  enable_tcp_reset               = each.value.enable_tcp_reset
}

resource "azurerm_lb_nat_pool" "this" {
  for_each = var.nat_pool != null ? var.nat_pool : {}

  name                           = each.value.name
  resource_group_name            = var.resource_group_name
  loadbalancer_id                = azurerm_lb.this.id
  frontend_ip_configuration_name = each.value.frontend_ip_configuration_name
  protocol                       = each.value.protocol
  frontend_port_start            = each.value.frontend_port_start
  frontend_port_end              = each.value.frontend_port_end
  backend_port                   = each.value.backend_port
  idle_timeout_in_minutes        = each.value.idle_timeout_in_minutes
  floating_ip_enabled            = each.value.enable_floating_ip
  tcp_reset_enabled              = each.value.enable_tcp_reset
}
