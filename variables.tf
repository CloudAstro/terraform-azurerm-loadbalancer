variable "diagnostic_settings" {
  type = map(object({
    name                           = string
    target_resource_id             = optional(string)
    eventhub_name                  = optional(string)
    eventhub_authorization_rule_id = optional(string)
    log_analytics_workspace_id     = optional(string)
    storage_account_id             = optional(string)
    log_analytics_destination_type = optional(string)
    partner_solution_id            = optional(string)
    enabled_log = optional(list(object({
      category       = optional(string)
      category_group = optional(string)
    })))
    metric = optional(object({
      category = optional(string, "AllMetrics")
      enabled  = optional(bool)
    }))
    timeouts = optional(object({
      create = optional(string, "30")
      update = optional(string, "30")
      read   = optional(string, "5")
      delete = optional(string, "60")
    }))
  }))
  default     = null
  description = <<DESCRIPTION
  * `diagnostic_settings` - (Optional) A map of objects that specify Diagnostic settings for azure resources.

  The following arguments are supported:
    * `name` - (Required) Specifies the name of the Diagnostic Setting. Changing this forces a new resource to be created.

    -> **NOTE:** If the name is set to 'service' it will not be possible to fully delete the diagnostic setting. This is due to legacy API support.
    * `target_resource_id` - (Optional) The ID of an existing Resource on which to configure Diagnostic Settings. Changing this forces a new resource to be created.
    * `eventhub_name` - (Optional) Specifies the name of the Event Hub where Diagnostics Data should be sent.

    -> **NOTE:** If this isn't specified then the default Event Hub will be used.
    * `eventhub_authorization_rule_id` - (Optional) Specifies the ID of an Event Hub Namespace Authorization Rule used to send Diagnostics Data.

    -> **NOTE:** This can be sourced from [the `azurerm_eventhub_namespace_authorization_rule` resource](eventhub_namespace_authorization_rule.html) and is different from [a `azurerm_eventhub_authorization_rule` resource](eventhub_authorization_rule.html).

    -> **NOTE:** At least one of `eventhub_authorization_rule_id`, `log_analytics_workspace_id`, `partner_solution_id` and `storage_account_id` must be specified.
    * `log_analytics_workspace_id` - (Optional) Specifies the ID of a Log Analytics Workspace where Diagnostics Data should be sent.

    -> **NOTE:** At least one of `eventhub_authorization_rule_id`, `log_analytics_workspace_id`, `partner_solution_id` and `storage_account_id` must be specified.
    * `storage_account_id` - (Optional) The ID of the Storage Account where logs should be sent.

    -> **NOTE:** At least one of `eventhub_authorization_rule_id`, `log_analytics_workspace_id`, `partner_solution_id` and `storage_account_id` must be specified.
    * `log_analytics_destination_type` - (Optional) Possible values are `AzureDiagnostics` and `Dedicated`. When set to `Dedicated`, logs sent to a Log Analytics workspace will go into resource specific tables, instead of the legacy `AzureDiagnostics` table.

    -> **NOTE:** This setting will only have an effect if a `log_analytics_workspace_id` is provided. For some target resource type (e.g., Key Vault), this field is unconfigurable. Please see [resource types](https://learn.microsoft.com/en-us/azure/azure-monitor/reference/tables/azurediagnostics#resource-types) for services that use each method. Please [see the documentation](https://docs.microsoft.com/azure/azure-monitor/platform/diagnostic-logs-stream-log-store#azure-diagnostics-vs-resource-specific) for details on the differences between destination types.
    * `partner_solution_id` - (Optional) The ID of the market partner solution where Diagnostics Data should be sent. For potential partner integrations, [click to learn more about partner integration](https://learn.microsoft.com/en-us/azure/partner-solutions/overview).

    -> **NOTE:** At least one of `eventhub_authorization_rule_id`, `log_analytics_workspace_id`, `partner_solution_id` and `storage_account_id` must be specified.
    An `enabled_log` block supports the following:
      * `category` - (Optional) The name of a Diagnostic Log Category for this Resource.

      -> **NOTE:** The Log Categories available vary depending on the Resource being used. You may wish to use [the `azurerm_monitor_diagnostic_categories` Data Source](../d/monitor_diagnostic_categories.html) or [list of service specific schemas](https://docs.microsoft.com/azure/azure-monitor/platform/resource-logs-schema#service-specific-schemas) to identify which categories are available for a given Resource.
      * `category_group` - (Optional) The name of a Diagnostic Log Category Group for this Resource.

      -> **NOTE:** Not all resources have category groups available.

      -> **NOTE:** Exactly one of `category` or `category_group` must be specified.
    A `metric` block supports the following:
      * `category` - (Required) The name of a Diagnostic Metric Category for this Resource.

      * -> **NOTE:** The Metric Categories available vary depending on the Resource being used. You may wish to use [the `azurerm_monitor_diagnostic_categories` Data Source](../d/monitor_diagnostic_categories.html) to identify which categories are available for a given Resource.
      * `enabled` - (Optional) Is this Diagnostic Metric enabled? Defaults to `true`.
    The `timeouts` block allows you to specify [timeouts](https://www.terraform.io/language/resources/syntax#operation-timeouts) for certain actions:
      * `create` - (Defaults to 30 minutes) Used when creating the Diagnostics Setting.
      * `update` - (Defaults to 30 minutes) Used when updating the Diagnostics Setting.
      * `read` - (Defaults to 5 minutes) Used when retrieving the Diagnostics Setting.
      * `delete` - (Defaults to 60 minutes) Used when deleting the Diagnostics Setting.
  Example Input:
  ```
  diagnostic_settings = {
    "load_balancer_1" = {
      name                           = "diagnostic_settings"
      target_resource_id             = null
      eventhub_name                  = null
      eventhub_authorization_rule_id = null
      log_analytics_workspace_id     = "/subscriptions/xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx/resourceGroups/myResourceGroup/providers/Microsoft.OperationalInsights/workspaces/myLogAnalyticsWorkspace"
      storage_account_id             = "/subscriptions/xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx/resourceGroups/myResourceGroup/providers/Microsoft.Network/loadBalancers/my_load_balancer_1"
      log_analytics_destination_type = null
      partner_solution_id            = null
      enabled_log = [
        {
          category       = "LoadBalancerHealthEvent"
          category_group = null
        },
        {
          category       = null
          category_group = allLogs
        }
      ]
      metric = {
        category = "AllMetrics"
        enabled  = true
      }
    }
  }
  ```
  DESCRIPTION
}

# management_lock
variable "management_lock" {
  type = map(object({
    name       = string
    scope      = optional(string)
    lock_level = string
    notes      = optional(string)
    timeouts = optional(object({
      create = optional(string, "30")
      read   = optional(string, "5")
      delete = optional(string, "30")
    }))
  }))
  default     = null
  description = <<DESCRIPTION
  * `management_lock` - (Optional) The `management_lock` block resource as defined below.
    * `name` - (Required) Specifies the name of the Management Lock. Changing this forces a new resource to be created.
    * `scope` - (Required) Specifies the scope at which the Management Lock should be created. Changing this forces a new resource to be created.
    * `lock_level` - (Required) Specifies the Level to be used for this Lock. Possible values are `CanNotDelete` and `ReadOnly`. Changing this forces a new resource to be created.

    ~> **Note:** `CanNotDelete` means authorized users are able to read and modify the resources, but not delete. `ReadOnly` means authorized users can only read from a resource, but they can't modify or delete it.
    * `notes` - (Optional) Specifies some notes about the lock. Maximum of 512 characters. Changing this forces a new resource to be created.

  The `timeouts` block allows you to specify [timeouts](https://www.terraform.io/language/resources/syntax#operation-timeouts) for certain actions:
    * `create` - (Defaults to 30 minutes) Used when creating the Management Lock.
    * `read` - (Defaults to 5 minutes) Used when retrieving the Management Lock.
    * `delete` - (Defaults to 30 minutes) Used when deleting the Management Lock.

    Example Input:
    ```
    management_lock = {
      lock1 = {
        name       = "lock1"
        lock_level = "ReadOnly"
        notes      = "This is a test lock"
      }
    }
    ```
  DESCRIPTION
}

variable "role_assignments" {
  type = map(object({
    role_definition_id_or_name             = string
    principal_id                           = string
    description                            = optional(string)
    skip_service_principal_aad_check       = optional(bool, false) # only set to true IF using service principal
    condition                              = optional(string)
    condition_version                      = optional(string) # Valid values are 2.0
    delegated_managed_identity_resource_id = optional(string)
  }))
  default     = null
  description = <<DESCRIPTION
  * `role assignments` - (Optional) A map of objects that assigns a given principal (user or group) to a given role.

    * `role_definition_id_or_name` - The ID or name of the role definition to assign to the principal.
    * `principal_id` - The ID of the principal to assign the role to.
    * `description` - (Optional) A description of the role assignment.
    * `skip_service_principal_aad_check` - (Optional) If set to true, skips the Azure Active Directory check for the service principal in the tenant. This should only be set to true if using a service principal. Defaults to false.
    * `condition` - (Optional) A condition that will be used to scope the role assignment.
    * `condition_version` - (Optional) The version of the condition syntax. Valid values are `2.0`. Defaults to null.
    * `delegated_managed_identity_resource_id` - (Optional) The resource ID of the delegated managed identity.

  Example Input:
  ```
  role_assignments = {
    role_assignment_1 = {
      role_definition_id_or_name             = "Contributor"
      principal_id                           = "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
      skip_service_principal_aad_check       = true
    },
    role_assignment_2 = {
      role_definition_id_or_name             = "Storage Blob Data Reader"
      principal_id                           = "yyyyyyyy-yyyy-yyyy-yyyy-yyyyyyyyyyyy"
      description                            = "Example role assignment 2 of reader role"
      skip_service_principal_aad_check       = false
      condition                              = "@Resource[Microsoft.Storage/storageAccounts/blobServices/containers:ContainerName] StringEqualsIgnoreCase `foo_storage_container`"
      condition_version                      = "2.0"
    }
  }
  ```
  DESCRIPTION
}

variable "tags" {
  type        = map(string)
  default     = null
  description = <<DESCRIPTION
  * `tags` - The tags to apply to the Load Balancer.

  Example Input:
  ```
  tags = {
    environment = "production"
    owner       = "team-a"
  }
  ```
  DESCRIPTION
}
