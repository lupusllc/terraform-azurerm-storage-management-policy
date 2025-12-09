output "storage_management_policies" {
  description = "The storage management policies."
  value       = azurerm_storage_management_policy.this
}

### Debug Only

output "var_storage_management_policies" {
  value = var.storage_management_policies
}

output "local_storage_management_policies" {
  value = local.storage_management_policies
}
