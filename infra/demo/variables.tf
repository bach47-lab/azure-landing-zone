variable "owner_tag" {
  description = "Value of the owner tag required by policy."
  type        = string
  default     = "bach47-lab"
}

variable "image_owner" {
  description = "GitHub account that publishes the container images."
  type        = string
  default     = "bach47-lab"
}

variable "vm_size" {
  description = "VM size. B4ms is the only 4 vCPU size the student quota allows."
  type        = string
  default     = "Standard_B4ms"
}
