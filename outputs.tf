output "lb" {
  value       = azurerm_lb.this
  description = <<DESCRIPTION
  * `name` - Specifies the name of the Load Balancer.
  * `resource_group_name` -  The name of the Resource Group in which to create the Load Balancer.
  * `location` - Specifies the supported Azure Region where the Load Balancer should be created.
  * `edge zone` - Specifies the Edge Zone within the Azure Region where this Load Balancer should exist.
  * `sku` - The SKU of the Azure Load Balancer.
  * `sku_tier` - The SKU tier of this Load Balancer.
  * `frontend_ip_configuration` - A map of objects frontend ip configuration objects.
  * `backend_address_pool` - A map of objects that creates one or more backend pools
  * `probe` - A map of objects that specify the Load Balancer probes to be created.
  * `rule` - A list of objects that specifies the Load Balancer rules for the Load Balancer.

  The `frontend_ip_configuration` block supports the following:

    * `name` - Specifies the name of the frontend IP configuration.
    * `zones` - Specifies a list of Availability Zones in which the IP Address for this Load Balancer should be located.
    * `subnet_id` - The ID of the Subnet which should be associated with the IP Configuration.
    * `gateway_load_balancer_frontend_ip_configuration_id` - The Frontend IP Configuration ID of a Gateway SKU Load Balancer.
    * `private_ip_address` - Private IP Address to assign to the Load Balancer. The last one and first four IPs in any range are reserved and cannot be manually assigned.
    * `private_ip_address_allocation` - The allocation method for the Private IP Address used by this Load Balancer.
    * `private_ip_address_version` - The version of IP that the Private IP Address is
    * `public_ip_address_id` - The ID of a Public IP Address which should be associated with the Load Balancer.
    * `public_ip_prefix_id` - The ID of a Public IP Prefix which should be associated with the Load Balancer.

  * `backend_address_pool` - A map of objects that creates one or more backend pools

    * `name`- Specifies the name of the Backend Address Pool.
    * `synchronous_mode` - The backend address synchronous mode for the Backend Address Pool.
    * `virtual_network_resource_id` - The ID of the virtual network that the backend pool should be associated with.
    * `tunnel_interfaces` - A map of objects that creates one or more tunnel interfaces for the backend pool
      * `identifier` - The identifier of the tunnel interface
      * `type` - The traffic type of this Gateway Load Balancer Tunnel Interface.
      * `protocol` - The protocol used for this Gateway Load Balancer Tunnel Interface.
      * `port` - The port number that this Gateway Load Balancer Tunnel Interface listens to.

  * `probe` - A map of objects that specify the Load Balancer probes to be created.

    * `name` - Specifies the name of the Probe.
    * `protocol` - Specifies the protocol of the end point.
    * `port` - Port on which the Probe queries the backend endpoint.
    * `probe_threshold` - The number of consecutive successful or failed probes that allow or deny traffic to this endpoint.
    * `request_path` - The URI used for requesting health status from the backend endpoint.
    * `interval_in_seconds` - The interval, in seconds between probes to the backend endpoint for health status.
    * `number_of_probes` - The number of failed probe attempts after which the backend endpoint is removed from rotation.

  * `rule` - A list of objects that specifies the Load Balancer rules for the Load Balancer.

    * `name` - Specifies the name of the LB Rule. Changing this forces a new resource to be created.
    * `frontend_ip_configuration_name` - The name of the frontend IP configuration to which the rule is associated.
    * `protocol` - The transport protocol for the external endpoint.
    * `frontend_port` - The port for the external endpoint.
    * `backend_port` - The port used for internal connections on the endpoint.
    * `backend_address_pool_object_names` - A refernce to the names of backend address pools in the load balancer, used to retrieve their associated resource IDs.
    * `probe_resource_id` - A reference to a Probe used by this Load Balancing Rule.
    * `enable_floating_ip` - Are the Floating IPs enabled for this Load Balancer Rule?
    * `idle_timeout_in_minutes` - Specifies the idle timeout in minutes for TCP connections.
    * `load_distribution` - Specifies the load balancing distribution type to be used by the Load Balancer.
    * `disable_outbound_snat` - Is snat enabled for this Load Balancer Rule.
    * `enable_tcp_reset` - Is TCP Reset enabled for this Load Balancer Rule?

Example output:
```
output "name" {
  value = module.module_name.lb.name
}
```
DESCRIPTION
}
