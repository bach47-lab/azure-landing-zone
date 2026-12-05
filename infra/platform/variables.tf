variable "admin_object_id" {
  description = "Object ID of the human administrator who gets read access to the management group tree."
  type        = string
}

variable "policy_enforce" {
  description = "false = audit mode (policies report but do not block). true = policies block non-compliant changes."
  type        = bool
  default     = false
}

variable "allowed_location" {
  description = "The only region where resources may be created."
  type        = string
  default     = "francecentral"
}
