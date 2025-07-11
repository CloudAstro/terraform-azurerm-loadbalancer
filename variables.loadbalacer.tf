variable "name" {
  type        = string
  description = <<DESCRIPTION
  * `name` - (Required) Specifies the name of the Load Balancer. Changing this forces a new resource to be created.

  Example Input:
  ```
  name = "lb-example"
  ```
  DESCRIPTION
}

variable "resource_group_name" {
  type        = string
  description = <<DESCRIPTION
  * `resource_group_name` -  (Required) The name of the Resource Group in which to create the Load Balancer. Changing this forces a new resource to be created.

  Example Input:
  ```
  resource_group_name = "rg-lb-example"
  ```
  DESCRIPTION
}

variable "location" {
  type        = string
  description = <<DESCRIPTION
  * `location` - (Required) Specifies the supported Azure Region where the Load Balancer should be created. Changing this forces a new resource to be created.
  The full list of Azure regions can be found at: https://azure.microsoft.com/regions

  Example Input:
  ```
  location = "ger-west-central"
  ```
  DESCRIPTION
}

variable "edge_zone" {
  type        = string
  default     = null
  description = <<DESCRIPTION
  * `edge_zone` - (Optional) Specifies the Edge Zone within the Azure Region where this Load Balancer should exist. Changing this forces a new Load Balancer to be created.
  The Microsoft.Network/AllowGatewayLoadBalancer feature is required to be registered in order to use the Gateway SKU. The feature can only be registered by the Azure service team, please submit an Azure support ticket for that.
  Example Input:
  ```
  edge_zone = "my-edge-zone"
  ```
  DESCRIPTION
}

variable "sku" {
  type        = string
  default     = "Standard"
  description = <<DESCRIPTION
  * `sku` - (Optional) The SKU of the Azure Load Balancer. Accepted values are Basic, Standard and Gateway. Defaults to Standard. Changing this forces a new resource to be created.

  -> **NOTE:** The Microsoft.Network/AllowGatewayLoadBalancer feature is required to be registered in order to use the Gateway SKU. The feature can only be registered by the Azure service team, please submit an Azure support ticket for that.
  Example Input:
  ```
  sku = "Standard"
  ```
  DESCRIPTION

  validation {
    condition     = contains(["Basic", "Gateway", "Standard"], var.sku)
    error_message = "The acceptable values for `sku` are `Basic`, `Gateway`, or `Standard`"
  }
}

variable "sku_tier" {
  type    = string
  default = "Regional"
  validation {
    condition     = contains(["Global", "Regional"], var.sku_tier)
    error_message = "The acceptable values for `sku_tier` are Global or Regional"
  }
  description = <<DESCRIPTION
  * `sku_tier` - (Optional) The SKU tier of this Load Balancer. Possible values are Global and Regional. Defaults to Regional. Changing this forces a new resource to be created.

  Example Input:
  ```
  sku_tier = "Regional"
  ```
  DESCRIPTION
}

variable "frontend_ip_configuration" {
  type = map(object({
    name                                               = string
    zones                                              = optional(list(string))
    subnet_id                                          = optional(string)
    gateway_load_balancer_frontend_ip_configuration_id = optional(string)
    private_ip_address                                 = optional(string)
    private_ip_address_allocation                      = optional(string, "Dynamic")
    private_ip_address_version                         = optional(string)
    public_ip_address_id                               = optional(string)
    public_ip_prefix_id                                = optional(string)
  }))
  validation {
    condition = length([for obj in var.frontend_ip_configuration :
      true
    if(contains(["Dynamic", "Static"], obj.private_ip_address_allocation))]) == length(var.frontend_ip_configuration)
    error_message = "The accepted values for `frontend_private_ip_address_allocation` are `Dynamic` or `Static`"
  }
  description = <<DESCRIPTION
  * `frontend_ip_configuration` - (Required) A map of objects.
  The `frontend_ip_configuration` block supports the following:

    * `name` - (Required) Specifies the name of the frontend IP configuration.
    * `zones` - (Optional) Specifies a list of Availability Zones in which the IP Address for this Load Balancer should be located.

    -> **NOTE:** Availability Zones are only supported with a [Standard SKU](https://docs.microsoft.com/azure/load-balancer/load-balancer-standard-availability-zones) and [in select regions](https://docs.microsoft.com/azure/availability-zones/az-overview) at this time.
    * `subnet_id` - (Optional) The ID of the Subnet which should be associated with the IP Configuration.
    * `gateway_load_balancer_frontend_ip_configuration_id` - (Optional) The Frontend IP Configuration ID of a Gateway SKU Load Balancer.
    * `private_ip_address` - (Optional) Private IP Address to assign to the Load Balancer. The last one and first four IPs in any range are reserved and cannot be manually assigned.
    * `private_ip_address_allocation` - (Optional) The allocation method for the Private IP Address used by this Load Balancer. Possible values as `Dynamic` and `Static`.
    * `private_ip_address_version` - (Optional) The version of IP that the Private IP Address is. Possible values are `IPv4` or `IPv6`.
    * `public_ip_address_id` - (Optional) The ID of a Public IP Address which should be associated with the Load Balancer.
    * `public_ip_prefix_id` - (Optional) The ID of a Public IP Prefix which should be associated with the Load Balancer. Public IP Prefix can only be used with outbound rules.

  Example Input:
  ```
  frontend_ip_configuration = {
    ipconfig = {
      name                            = "frontend-ipconfig"
      subnet_id                       = "/subscriptions/xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx/resourceGroups/myResourceGroup/providers/Microsoft.Network/virtualNetworks/myVNet/subnets/mySubnet"
      private_ip_address              = 10.0.0.5/28
      private_ip_address_allocation   = "Static"
      private_ip_address_version      = "IPv4"
      zones                           = ["None"]
    }
  }
  ```
  DESCRIPTION
}

variable "timeouts" {
  type = object({
    create = optional(string, "30")
    read   = optional(string, "5")
    update = optional(string, "30")
    delete = optional(string, "30")
  })
  default     = null
  description = <<DESCRIPTION
  The `timeouts` block allows you to specify [timeouts](https://www.terraform.io/language/resources/syntax#operation-timeouts) for certain actions:
    * `create` - (Defaults to 30 minutes) Used when creating the Public IP.
    * `read` - (Defaults to 5 minutes) Used when retrieving the Public IP.
    * `update` - (Defaults to 30 minutes) Used when updating the Public IP.
    * `delete` - (Defaults to 30 minutes) Used when deleting the Public IP.
  DESCRIPTION
}

variable "backend_address_pool" {
  type = map(object({
    name               = string
    synchronous_mode   = optional(string)
    virtual_network_id = optional(string)
    tunnel_interfaces = optional(map(object({
      identifier = number
      type       = string
      protocol   = string
      port       = number
    })), {})
    network_interface_association = optional(map(object({
      network_interface_id  = string
      ip_configuration_name = string
    })), {})
    address = optional(map(object({
      ip_address                          = optional(string)
      name                                = string
      virtual_network_id                  = optional(string)
      backend_address_ip_configuration_id = optional(string)
    })), {})
    timeouts = optional(object({
      create = optional(string, "30")
      read   = optional(string, "5")
      update = optional(string, "30")
      delete = optional(string, "30")
    }))
  }))
  description = <<DESCRIPTION
  * `backend_address_pool` - (Optional) A map of objects that creates one or more backend pools with nested network interfaces
    * `name`- (Required) Specifies the name of the Backend Address Pool. Changing this forces a new resource to be created.
    * `synchronous_mode` - (Optional) The backend address synchronous mode for the Backend Address Pool. Possible values are `Automatic` and `Manual`. This is required with `virtual_network_id`. Changing this forces a new resource to be created.

    -> **NOTE:** The `synchronous_mode` can set only for Load Balancer with `Standard` SKU.
    * `virtual_network_id` - (Optional) The ID of the virtual network that the backend pool should be associated with. Sets pool to use only backend addresses via private IP. Leave empty if using network interfaces or mix of network interfaces and backend addresses.
    * `tunnel_interfaces` - (Optional) A map of objects that creates one or more tunnel interfaces for the backend pool
      * `identifier` - (Required) The identifier of the tunnel interface
      * `type` - (Required) The traffic type of this Gateway Load Balancer Tunnel Interface. Possible values are None, Internal and External.
      * `protocol` -  (Required) The protocol used for this Gateway Load Balancer Tunnel Interface. Possible values are None, Native and VXLAN.
      * `port` - (Required) The port number that this Gateway Load Balancer Tunnel Interface listens to.

    * `network_interface_association` - (Optional) A map of objects that associates one or more backend address pool network interfaces

      * `ip_configuration_name` - (Optional) The name of the IP configuration that this network interface should be associated with
      * `network_interface_id` - (Optional) The ID of the network interface that should be associated with the backend address pool

    * `address` - (Optional) A map of objects.

    -> **Note:** Backend Addresses can only be added to a `Standard` SKU Load Balancer. Cross region load balancer is for Load Balancer with `Global` SKU.

    The `address` block supports the following:
      * `ip_address`- (Optional) The static IP address which should be allocated to the backend address pool.
      * `name`- (Optional) The name of the backend address pool address, if adding an address. Changing this forces a new backend address pool address to be created.  * `virtual_network_resource_id`: (Optional) The ID of the virtual network that the backend address pool address should be associated with. Helps with mapping to correct backend pool.
      * `backend_address_ip_configuration_id` - (Optional) The ip config ID of the regional load balancer that's added to the global load balancer's backend address pool.

      -> **Note:** For cross-region load balancer, please append the name of the load balancers, virtual machines, and other resources in each region with a -R1 and -R2.

  Example Input:
  ```
  backend_address_pool = {
    pool_1 = {
      name = "backendPool1"
      network_interface_association = {
        nic1 = {
          network_interface_id  = "network_interface_id"
          ip_configuration_name = "ip_configuration_name"
        }
      }
    }

    pool_2 = {
      name                        = "backendPool2"
      synchronous_mode            = "Manual"
      virtual_network_id = "virtual_network_id"

      address = {
        addr1 = {
          ip_address                       = "ip_address"
          name                             = "example"
        }
      }
    }
  }
  ```
  DESCRIPTION
}

variable "nat_pool" {
  type = map(object({
    name                           = string
    frontend_ip_configuration_name = string
    protocol                       = string
    frontend_port_start            = number
    frontend_port_end              = number
    backend_port                   = number
    idle_timeout_in_minutes        = optional(number, 4)
    enable_floating_ip             = optional(bool, false)
    enable_tcp_reset               = optional(bool, false)
  }))
  default     = null
  description = <<DESCRIPTION
  * `nat_pool` - (Optional) A map of objects that define the inbound NAT rules for a Load Balancer. Each object has the following

    * `name` - (Required) The name of the Load Balancer rule. Changing this forces a new resource to be created.
    * `resource_group_name` - (Optional) The name of the resource group in which to create the resource. Changing this forces a new resource to be created.
    * `frontend_ip_configuration_name` - (Required) The name of the frontend IP configuration to which the rule is associated with
    * `protocol` - (Required) The transport protocol for the external endpoint. Possible values are All, Tcp, or Udp.
    * `frontend_port_start` - (Required) The first port number in the range of external ports that will be used to provide Inbound NAT to NICs associated with this Load Balancer. Possible values range between 1 and 65534, inclusive.
    * `frontend_port_end` - (Required) The last port number in the range of external ports that will be used to provide Inbound NAT to NICs associated with this Load Balancer. Possible values range between 1 and 65534, inclusive.
    * `backend_port` - (Required) The port used for the internal endpoint. Possible values range between 1 and 65535, inclusive.
    * `idle_timeout_in_minutes` - (Optional) Specifies the idle timeout in minutes for TCP connections. Valid values are between 4 and 30 minutes. Defaults to 4 minutes.
    * `enable_floating_ip` - (Optional) A boolean parameter to determine if there are floating IPs enabled for this Load Balancer NAT rule. A "floating” IP is reassigned to a secondary server in case the primary server fails. Required to configure a SQL AlwaysOn Availability Group. Defaults to false.
    * `enable_tcp_reset` - (Optional) A boolean to determine if TCP Reset is enabled for this Load Balancer rule. Defaults to false.

  Example Input:
  ```
  nat_pool = {
    nat_pool_1 = {
      name                           = "SampleApplicationPool"
      frontend_ip_configuration_name = "PublicIPAddress"
      protocol                       = "Tcp"
      frontend_port_start            = 80
      frontend_port_end              = 81
      backend_port                   = 8080
    }
  }
  ```
  DESCRIPTION
}

variable "nat_rule" {
  type = map(object({
    name                             = string
    resource_group_name              = optional(string)
    frontend_ip_configuration_name   = string
    protocol                         = string
    frontend_port                    = optional(number)
    backend_port                     = string
    frontend_port_start              = optional(number)
    frontend_port_end                = optional(number)
    backend_address_pool_object_name = optional(string)
    idle_timeout_in_minutes          = optional(number, 4)
    enable_floating_ip               = optional(bool, false)
    enable_tcp_reset                 = optional(bool, false)
  }))
  default = null
  validation {
    condition = (
      var.nat_rule == null || (
        length([
          for obj in(var.nat_rule != null ? values(var.nat_rule) : []) :
          true if contains(["Udp", "Tcp", "All"], obj.protocol)
        ]) == length(var.nat_rule != null ? values(var.nat_rule) : [])
      )
    )
    error_message = "The accepted values for `protocol` are Udp, Tcp, or All."
  }
  validation {
    condition = (
      var.nat_rule == null || (
        length([
          for obj in(var.nat_rule != null ? values(var.nat_rule) : []) :
          true if(
            obj.backend_port == null || obj.backend_port == 0 && obj.protocol == "All"
          ) || (obj.backend_port >= 1 && obj.backend_port <= 65535 && obj.protocol != null)
        ]) == length(var.nat_rule != null ? values(var.nat_rule) : [])
      )
    )
    error_message = "The value for `backend_port` must be between 1 and 65535 if protocol is not set to All."
  }
  validation {
    condition = (
      var.nat_rule == null || (
        length([
          for obj in(var.nat_rule != null ? values(var.nat_rule) : []) :
          true if obj.idle_timeout_in_minutes >= 4 && obj.idle_timeout_in_minutes <= 30
        ]) == length(var.nat_rule != null ? values(var.nat_rule) : [])
      )
    )
    error_message = "The value for `idle_timeout_in_minutes` must be between 4 and 30."
  }
  description = <<DESCRIPTION
  * `nat_rule` - (Optional) A map of objects that specifies the creation of NAT rules.

    * `name` - (Required) Specifies the name of the NAT Rule. Changing this forces a new resource to be created.
    * `resource_group_name` - (Optional) The name of the resource group in which to create the resource. Changing this forces a new resource to be created.
    * `frontend_ip_configuration_name` - (Required) The name of the frontend IP configuration exposing this rule.
    * `protocol` - (Required) The transport protocol for the external endpoint. Possible values are `Udp`, `Tcp` or `All`.
    * `frontend_port` - (Optional) The port for the external endpoint. Port numbers for each Rule must be unique within the Load Balancer. Possible values range between 1 and 65534, inclusive.
    * `backend_port` - (Required) The port used for internal connections on the endpoint. Possible values range between 1 and 65535, inclusive.
    * `frontend_port_start` - (Optional) The port range start for the external endpoint. This property is used together with BackendAddressPool and FrontendPortRangeEnd. Individual inbound NAT rule port mappings will be created for each backend address from BackendAddressPool. Acceptable values range from 1 to 65534, inclusive.
    * `frontend_port_end` - (Optional) The port range end for the external endpoint. This property is used together with BackendAddressPool and FrontendPortRangeStart. Individual inbound NAT rule port mappings will be created for each backend address from BackendAddressPool. Acceptable values range from 1 to 65534, inclusive.
    * `backend_address_pool_object_name` - (Optional) Specifies a reference to backendAddressPool resource.
    * `idle_timeout_in_minutes` - (Optional) Specifies the idle timeout in minutes for TCP connections. Valid values are between `4` and `30` minutes. Defaults to `4` minutes.
    * `enable_floating_ip` - (Optional) Are the Floating IPs enabled for this Load Balancer Rule? A "floating” IP is reassigned to a secondary server in case the primary server fails. Required to configure a SQL AlwaysOn Availability Group. Defaults to `false`.
    * `enable_tcp_reset` - (Optional) Is TCP Reset enabled for this Load Balancer Rule?

  Example Input:

  ```
  nat_rule {
    nat_rule1 {
      name                           = "RDPAccess"
      frontend_ip_configuration_name = "PublicIPAddress"
      protocol                       = "Tcp"
      backend_port                   = 3389
      frontend_port_start            = 3000
      frontend_port_end              = 3389
    }
  }
  ```
  DESCRIPTION
}

variable "outbound_rule" {
  type = map(object({
    name                             = string
    backend_address_pool_object_name = string
    protocol                         = string
    enable_tcp_reset                 = optional(bool, false)
    allocated_outbound_ports         = optional(number, 1024)
    idle_timeout_in_minutes          = optional(number, 4)
    frontend_ip_configurations = optional(list(object({
      name = string
    })))
  }))
  default     = null
  description = <<DESCRIPTION
  * `outbound_rule` - (Optional) A map of objects that define the outbound rules for a Load Balancer. Each object is identified by a unique key in the map and has the following properties:

    * `name` - (Required) Specifies the name of the Outbound Rule. Changing this forces a new resource to be created.
    * `backend_address_pool_object_name` - (Required) refers to the names of backend address pools in the load balancer, used to retrieve their associated resource IDs.
    * `protocol` - (Required The transport protocol for the external endpoint. Possible values are `Udp`, `Tcp` or `All`.
    * `enable_tcp_reset` - (Optional) Receive bidirectional TCP Reset on TCP flow idle timeout or unexpected connection termination. This element is only used when the protocol is set to TCP.
    * `allocated_outbound_ports` - (Optional) The number of outbound ports to be used for NAT. Defaults to `1024`.
    * `idle_timeout_in_minutes` - (Optional) The timeout for the TCP idle connection Defaults to `4`.
    * `frontend_ip_configuration` - (Optional) One or more `frontend_ip_configuration` blocks as defined below.
      * `name` - (Required) The name of the Frontend IP Configuration.

  Example Input:
  ```
  outbound_rule {
    outbound_rule1 {
      name                             = "OutboundRule"
      protocol                         = "Tcp"
      backend_address_pool_object_name = "pool_1"
      frontend_ip_configuration {
        name = "PublicIPAddress"
      }
    }
  }
  ```
  DESCRIPTION
}

variable "probe" {
  type = map(object({
    name                            = string
    protocol                        = optional(string, "Tcp")
    port                            = number
    probe_threshold                 = optional(number, 1)
    request_path                    = optional(string)
    interval_in_seconds             = optional(number, 15)
    number_of_probes_before_removal = optional(number, 2)
    timeouts = optional(object({
      create = optional(string, "30")
      read   = optional(string, "5")
      update = optional(string, "30")
      delete = optional(string, "30")
    }))
  }))
  default = null
  validation {
    condition = (
      var.probe == null || (
        length([
          for obj in(var.probe != null ? values(var.probe) : []) :
          true if contains(["Tcp", "Http", "Https"], obj.protocol)
        ]) == length(var.probe != null ? values(var.probe) : [])
      )
    )
    error_message = "The accepted values for `protocol` are Tcp, Http, or Https protocol."
  }
  validation {
    condition = (
      var.probe == null || (
        length([
          for obj in(var.probe != null ? values(var.probe) : []) :
          true if obj.port >= 1 && obj.port <= 65535
        ]) == length(var.probe != null ? values(var.probe) : [])
      )
    )
    error_message = "The value for `port` must be between 1 and 65535."
  }
  validation {
    condition = (
      var.probe == null || (
        length([
          for obj in(var.probe != null ? values(var.probe) : []) :
          true if obj.probe_threshold >= 1 && obj.probe_threshold <= 100
        ]) == length(var.probe != null ? values(var.probe) : [])
      )
    )
    error_message = "The value for `probe_threshold` must be between 1 and 100."
  }
  validation {
    condition = (
      var.probe == null || (
        length([
          for obj in(var.probe != null ? values(var.probe) : []) :
          true if(contains(["Tcp"], obj.protocol) && obj.request_path == null) || (contains(["Http", "Https"], obj.protocol) && obj.request_path != null)
        ]) == length(var.probe != null ? values(var.probe) : [])
      )
    )
    error_message = "A request path is only valid for Http and Https protocol."
  }
  validation {
    condition = (
      var.probe == null || (
        length([
          for obj in(var.probe != null ? values(var.probe) : []) :
          true if obj.number_of_probes_before_removal >= 2
        ]) == length(var.probe != null ? values(var.probe) : [])
      )
    )
    error_message = "The value for `number_of_probes_before_removal` must be at least 2."
  }
  description = <<DESCRIPTION
  * `probe` - (Optional) A map of objects that specify the Load Balancer probes to be created.

    * `name` - (Required) Specifies the name of the Probe. Changing this forces a new resource to be created.
    * `protocol` - (Optional) Specifies the protocol of the end point. Possible values are `Http`, `Https` or `Tcp`. If TCP is specified, a received ACK is required for the probe to be successful. If HTTP is specified, a 200 OK response from the specified URI is required for the probe to be successful. Defaults to `Tcp`.
    * `port` - (Required) Port on which the Probe queries the backend endpoint. Possible values range from 1 to 65535, inclusive.
    * `probe_threshold` - (Optional) The number of consecutive successful or failed probes that allow or deny traffic to this endpoint. Possible values range from `1` to `100`. The default value is `1`.
    * `request_path` - (Optional) The URI used for requesting health status from the backend endpoint. Required if protocol is set to `Http` or `Https`. Otherwise, it is not allowed.
    * `interval_in_seconds` - (Optional) The interval, in seconds between probes to the backend endpoint for health status. The default value is 15, the minimum value is 5.
    * `number_of_probes` - (Optional) The number of failed probe attempts after which the backend endpoint is removed from rotation. Default to `2`. NumberOfProbes multiplied by intervalInSeconds value must be greater or equal to 10.Endpoints are returned to rotation when at least one probe is successful.

  Example Input:
  ```
  # Each type of probe
  probe = {
    probe1 = {
      name     = "probe_1"
      protocol = "Tcp"
      port     = 80
      interval_in_seconds = 5
      probe_threshold     = 3
    },
    probe2 = {
      name         = "probe_2"
      protocol     = "Http"
      port         = 80
      request_path = "/"
      interval_in_seconds = 5
      probe_threshold     = 3
    },
    probe3 = {
      name         = "probe_3"
      protocol     = "Https"
      port         = 443
      request_path = "/"
      interval_in_seconds = 5
      probe_threshold     = 3
    }
  }
  ```
  DESCRIPTION
}

variable "rule" {
  type = map(object({
    name                              = string
    frontend_ip_configuration_name    = string
    protocol                          = string
    frontend_port                     = number
    backend_port                      = number
    backend_address_pool_object_names = list(string) # multiple back end pools ONLY IF gateway sku load balancer
    probe_resource_id                 = optional(string)
    probe_object_name                 = optional(string)
    enable_floating_ip                = optional(bool, false)
    idle_timeout_in_minutes           = optional(number, 4)
    load_distribution                 = optional(string, "Default")
    disable_outbound_snat             = optional(bool, false) # set `diasble_outbound_snat` to true when same frontend ip configuration is referenced by outbout rule and lb rule
    enable_tcp_reset                  = optional(bool, false)
  }))
  default = null
  validation {
    condition = (
      var.rule == null || (
        length([
          for obj in(var.rule != null ? values(var.rule) : []) :
          true if contains(["Udp", "Tcp", "All"], obj.protocol)
        ]) == length(var.rule != null ? values(var.rule) : [])
      )
    )
    error_message = "The accepted values for `protocol` are Udp, Tcp, or All."
  }
  validation {
    condition = (
      var.rule == null || (
        length([
          for obj in(var.rule != null ? values(var.rule) : []) :
          true if obj.idle_timeout_in_minutes >= 4 && obj.idle_timeout_in_minutes <= 30
        ]) == length(var.rule != null ? values(var.rule) : [])
      )
    )
    error_message = "The value for `idle_timeout_in_minutes` must be between 4 and 30."
  }
  validation {
    condition = (
      var.rule == null || (
        length([
          for obj in(var.rule != null ? values(var.rule) : []) :
          true if contains(["Default", "SourceIP", "SourceIPProtocol"], obj.load_distribution)
        ]) == length(var.rule != null ? values(var.rule) : [])
      )
    )
    error_message = "The accepted values for `load_distribution` are Default, SourceIP, SourceIPProtocol."
  }
  description = <<DESCRIPTION
  * `rule` - (Optional) A list of objects that specifies the Load Balancer rules for the Load Balancer.

    * `name` - (Required) Specifies the name of the LB Rule. Changing this forces a new resource to be created.
    * `frontend_ip_configuration_name` - (Required) The name of the frontend IP configuration to which the rule is associated.
    * `protocol` - (Required) The transport protocol for the external endpoint. Possible values are `Tcp`, `Udp` or `All`.
    * `frontend_port` - (Required) The port for the external endpoint. Port numbers for each Rule must be unique within the Load Balancer. Possible values range between 0 and 65534, inclusive. A port of `0` means "Any Port".
    * `backend_port` - (Required) The port used for internal connections on the endpoint. Possible values range between 0 and 65535, inclusive. A port of `0` means "Any Port".
    * `backend_address_pool_object_names` - (Required) A refernce to the names of backend address pools in the load balancer, used to retrieve their associated resource IDs.
    * `probe_resource_id` - (Optional) A reference to a Probe used by this Load Balancing Rule.
    * `enable_floating_ip` - (Optional) Are the Floating IPs enabled for this Load Balancer Rule? A "floating” IP is reassigned to a secondary server in case the primary server fails. Required to configure a SQL AlwaysOn Availability Group. Defaults to `false`.
    * `idle_timeout_in_minutes` - (Optional) Specifies the idle timeout in minutes for TCP connections. Valid values are between `4` and `100` minutes. Defaults to `4` minutes.
    * `load_distribution` - (Optional) Specifies the load balancing distribution type to be used by the Load Balancer. Possible values are: `Default` – The load balancer is configured to use a 5 tuple hash to map traffic to available servers. `SourceIP` – The load balancer is configured to use a 2 tuple hash to map traffic to available servers. `SourceIPProtocol` – The load balancer is configured to use a 3 tuple hash to map traffic to available servers. Also known as Session Persistence, where in the Azure portal the options are called `None`, `Client IP` and `Client IP and Protocol` respectively. Defaults to `Default`.
    * `disable_outbound_snat` - (Optional) Is snat enabled for this Load Balancer Rule? Default `false`.
    * `enable_tcp_reset` - (Optional) Is TCP Reset enabled for this Load Balancer Rule?

  Example Input:
  ```
  rule = {
    rule_1 = {
      name                               = "myHTTPRule"
      frontend_ip_configuration_name     = "myFrontend"
      protocol = "Tcp" # default
      frontend_port = 80
      backend_port = 80
      backend_address_pool_object_names = ["myBackendPool"]
      probe_object_name                = "tcp1"
      idle_timeout_in_minutes = 15
      enable_tcp_reset = true
    }
  }
  ```
  DESCRIPTION
}
