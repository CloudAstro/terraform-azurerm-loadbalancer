resource "azurerm_management_lock" "this" {
  for_each = var.management_lock != null ? { for key, value in var.management_lock : key => value } : {}

  name       = each.value.name
  scope      = azurerm_lb.this.id
  lock_level = each.value.lock_level
  notes      = each.value.notes

  dynamic "timeouts" {
    for_each = each.value.timeouts != null ? [each.value.timeouts] : []

    content {
      create = timeouts.value.create
      read   = timeouts.value.read
      delete = timeouts.value.delete
    }
  }
}
