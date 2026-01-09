# Helps to combine data, easier debug and remove complexity in the main resource.

locals {
  storage_management_policies_list = [
    for index, storage_management_policy in var.storage_management_policies : {
      # Most will try and use key/value storage_management_policy first, then try applicable defaults and then null as a last resort.

      # There are several objects that are going to be encased in a list for dynamic block requirements, despite always being a single item.
      # The input variable is not required to be in a list for a better user experience since it's not needed or logical.
      # Since there are so many, we're not going to add this same comment throughout. Watch for "Dynamic Block:" comments.

      ### Basic

      index = index # Added in case it's ever needed, since for_each/for loops don't have inherent indexes.
      #rules = storage_management_policy.rules

      # Dynamic block: If object is null, provide an empty list. Otherwise, make a list of the merged object with nested dynamics.
      rules = storage_management_policy.rules == null ? [] : [merge(storage_management_policy.rules, {
        # Nested dynamic block: If object is null, provide an empty list. Otherwise, make a list of objects with nested dynamics.
        actions = storage_management_policy.rules.actions == null ? [] : [{
          # Nested dynamic blocks: If object is null, provide an empty list. Otherwise, make a list of the object.
          base_blob = storage_management_policy.rules.actions.base_blob == null ? [] : [storage_management_policy.rules.actions.base_blob]
          snapshot  = storage_management_policy.rules.actions.snapshot == null ? [] : [storage_management_policy.rules.actions.snapshot]
          version   = storage_management_policy.rules.actions.version == null ? [] : [storage_management_policy.rules.actions.version]
        }]
        # Nested dynamic block: If object is null, provide an empty object inside a list as a filter is required even if blank. Otherwise, make a list of the merged object with nested dynamics.
        filters = [merge(storage_management_policy.rules.filters, {
          # Nested dynamic block: If object is null, provide an empty list. Otherwise, make a list of the object.
          match_blob_index_tag = storage_management_policy.rules.filters.match_blob_index_tag == null ? [] : [storage_management_policy.rules.filters.match_blob_index_tag]
        })]
      })]

      # If storage_account_id is provided, use it directly.
      storage_account_id = storage_management_policy.storage_account_id != null ? storage_management_policy.storage_account_id : (
        # Otherwise, if storage_account_name and storage_account_resource_group_name are provided, construct the storage_account_id.
        storage_management_policy.storage_account_name != null && storage_management_policy.storage_account_resource_group_name != null ? format(
          "/subscriptions/%s/resourceGroups/%s/providers/Microsoft.Storage/storageAccounts/%s",
          var.configuration.subscription_id,
          storage_management_policy.storage_account_resource_group_name,
          storage_management_policy.storage_account_name
        ) : null
      )
      # If storage_account_id is not null, split out name to populate storage_account_name. If null, use storage_account_name directly.
      storage_account_name = storage_management_policy.storage_account_id != null ? split("/", storage_management_policy.storage_account_id)[8] : storage_management_policy.storage_account_name
      # If storage_account_id is not null, split out resource group name to populate storage_account_resource_group_name. If null, use storage_account_resource_group_name directly.
      storage_account_resource_group_name = storage_management_policy.storage_account_id != null ? split("/", storage_management_policy.storage_account_id)[4] : storage_management_policy.storage_account_resource_group_name
    }
  ]

  # Used to create unique id for for_each loops, as just using the name may not be unique.
  storage_management_policies = {
    for storage_management_policy in local.storage_management_policies_list : "${storage_management_policy.storage_account_resource_group_name}>${storage_management_policy.storage_account_name}" => storage_management_policy
  }
}
