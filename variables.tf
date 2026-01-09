### Defaults

### Required

### Dependencies

# This data source from root is used because using data calls in child modules can inadvertently cause resource recreation.
variable "configuration" {
  description = "Configuration data such as Tenant ID and Subscription ID."
  nullable    = false
  type = object({
    client_id       = string
    id              = string
    object_id       = string
    subscription_id = string
    tenant_id       = string
  })
}

### Resources

variable "storage_management_policies" {
  default     = [] # Defaults to an empty list.
  description = "Storage Management Policies"
  nullable    = false # This will treat null values as unset, which will allow for use of defaults.
  type = list(object({
    ### Basic

    # Policy rules.
    rules = optional(object({
      actions = optional(object({
        base_blob = optional(object({
          auto_tier_to_hot_from_cool_enabled = optional(bool, null) # Use with tier_to_cool_after_days_since_last_access_time_greater_than

          # Choose one of the following to define when to tier to cool:
          tier_to_cool_after_days_since_creation_greater_than         = optional(number, null)
          tier_to_cool_after_days_since_last_access_time_greater_than = optional(number, null) # last_access_time_enabled must be true on the storage account.
          tier_to_cool_after_days_since_modification_greater_than     = optional(number, null)

          # Choose one of the following to define when to tier to archive:
          tier_to_archive_after_days_since_creation_greater_than         = optional(number, null)
          tier_to_archive_after_days_since_last_access_time_greater_than = optional(number, null) # last_access_time_enabled must be true on the storage account.
          tier_to_archive_after_days_since_modification_greater_than     = optional(number, null)

          tier_to_archive_after_days_since_last_tier_change_greater_than = optional(number, null)

          # Choose one of the following to define when to tier to cold:
          tier_to_cold_after_days_since_creation_greater_than         = optional(number, null)
          tier_to_cold_after_days_since_last_access_time_greater_than = optional(number, null) # last_access_time_enabled must be true on the storage account.
          tier_to_cold_after_days_since_modification_greater_than     = optional(number, null)

          # Choose one of the following to define when to delete:
          delete_after_days_since_creation_greater_than         = optional(number, null)
          delete_after_days_since_last_access_time_greater_than = optional(number, null) # last_access_time_enabled must be true on the storage account.
          delete_after_days_since_modification_greater_than     = optional(number, null)

        }), null) # We can't use blank object or it will inject unwanted data, so null is used instead.
        snapshot = optional(object({
          change_tier_to_archive_after_days_since_creation               = optional(number, null)
          change_tier_to_cool_after_days_since_creation                  = optional(number, null)
          delete_after_days_since_creation_greater_than                  = optional(number, null)
          tier_to_archive_after_days_since_last_tier_change_greater_than = optional(number, null)
          tier_to_cold_after_days_since_creation_greater_than            = optional(number, null)
        }), null) # We can't use blank object or it will inject unwanted data, so null is used instead.
        version = optional(object({
          change_tier_to_archive_after_days_since_creation               = optional(number, null)
          change_tier_to_cool_after_days_since_creation                  = optional(number, null)
          delete_after_days_since_creation                               = optional(number, null)
          tier_to_archive_after_days_since_last_tier_change_greater_than = optional(number, null)
          tier_to_cold_after_days_since_creation_greater_than            = optional(number, null)
        }), null)                    # We can't use blank object or it will inject unwanted data, so null is used instead.
      }), null)                      # We can't use blank object or it will inject unwanted data, so null is used instead.
      enabled = optional(bool, true) # Defaults to true.
      filters = optional(object({
        blob_types   = optional(list(string), ["blockBlob"]) # blockBlob, appendBlob. Default is blockBlob.
        prefix_match = optional(list(string), [])
        match_blob_index_tag = optional(object({
          name      = string
          operation = optional(string, "==") # ==, !=
          value     = string
        }), null) # We can't use blank object or it will inject unwanted data, so null is used instead.
      }), {})     # A blank object will give us all the internal object defaults if not defined, which we want in this case.
      name = string
    }), null)                                                    # We can't use blank object or it will inject unwanted data, so null is used instead.
    storage_account_id                  = optional(string, null) # Can use name and resource group or id, id takes precedence.
    storage_account_name                = optional(string, null) # Can use name and resource group or id, id takes precedence.
    storage_account_resource_group_name = optional(string, null) # Can use name and resource group or id, id takes precedence.
  }))
}
