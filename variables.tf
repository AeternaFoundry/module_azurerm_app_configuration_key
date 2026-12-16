variable "app_configuration_keys" {
  description = <<EOT
Map of app_configuration_keys, attributes below
Required:
    - configuration_store_id
    - key
Optional:
    - content_type
    - etag
    - label
    - locked
    - tags
    - type
    - value
    - vault_key_reference
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    configuration_store_id = string
    key                    = string
    content_type           = optional(string)
    etag                   = optional(string)
    label                  = optional(string)
    locked                 = optional(bool)
    tags                   = optional(map(string))
    type                   = optional(string)
    value                  = optional(string)
    vault_key_reference    = optional(string)
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.app_configuration_keys : (
        can(regex("^(/[^/]+/[^/]+)+$", v.configuration_store_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_configuration_keys : (
        length(trimspace(v.key)) > 0
      )
    ])
    error_message = "must not be empty or only whitespace"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_configuration_keys : (
        v.type == null || (contains(["vault", "kv"], v.type))
      )
    ])
    error_message = "must be one of: \"vault\", \"kv\""
  }
  validation {
    condition = alltrue([
      for k, v in var.app_configuration_keys : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 4 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

