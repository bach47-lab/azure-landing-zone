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

variable "owner_tag" {
  description = "Value of the owner tag required by policy."
  type        = string
  default     = "bach47-lab"
}

variable "budget_email" {
  description = "Email address that receives budget alerts."
  type        = string
  sensitive   = true
}

variable "budget_amount" {
  description = "Monthly budget in the billing currency of the subscription."
  type        = number
  default     = 15
}

variable "budget_start_date" {
  description = "First day of a month, RFC 3339. Changing it recreates the budget."
  type        = string
  default     = "2026-12-01T00:00:00Z"
}
