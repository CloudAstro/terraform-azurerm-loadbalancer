locals {
  role_definition_resource_substring = "/providers/Microsoft.Authorization/roleDefinitions"

  network_interface_association = merge([
    for key, value in var.backend_address_pool : (
      value.network_interface_association != null ? {
        for ass_key, ass_value in value.network_interface_association :
        "${key}_${ass_key}" => {
          parent_key            = key
          network_interface_id  = ass_value.network_interface_id
          ip_configuration_name = ass_value.ip_configuration_name
        }
      } : null
    )
  ]...)

  # create a local for  Backend Pool(s) with IP addresses
  address = merge([
    for key, value in var.backend_address_pool : (
      value.address != null ? {
        for addr_key, addr_value in value.address :
        "${key}_${addr_key}" => {
          parent_key                          = key
          ip_address                          = addr_value.ip_address
          name                                = addr_value.name
          virtual_network_id                  = addr_value.virtual_network_id
          backend_address_ip_configuration_id = addr_value.backend_address_ip_configuration_id
        }
      } : null
    )
  ]...)
}
