variable "healthbots" {
  description = <<EOT
Map of healthbots, attributes below
Required:
    - location
    - name
    - resource_group_name
    - sku_name
Optional:
    - tags
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    location            = string
    name                = string
    resource_group_name = string
    sku_name            = string
    tags                = optional(map(string))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.healthbots : (
        (length(v.name) >= 2 && length(v.name) <= 64) && (can(regex("^[a-zA-Z0-9][a-zA-Z0-9_.-]*$", v.name)))
      )
    ])
    error_message = "all of: must be between 2 and 64 characters; must match ^[a-zA-Z0-9][a-zA-Z0-9_.-]*$"
  }
  validation {
    condition = alltrue([
      for k, v in var.healthbots : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.healthbots : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.healthbots : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.healthbots : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.healthbots : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.healthbots : (
        contains(["C1", "C0", "F0", "PES", "S1"], v.sku_name)
      )
    ])
    error_message = "must be one of: \"C1\", \"C0\", \"F0\", \"PES\", \"S1\""
  }
  validation {
    condition = alltrue([
      for k, v in var.healthbots : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

