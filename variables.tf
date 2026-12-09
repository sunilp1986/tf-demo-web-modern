variable "region" {
  type    = string
  default = "us-east-1"
}

variable "app_name" {
  type    = string
  default = "tfdemo-web"
}

variable "security_group_id" {
  type        = string
  description = "Existing security group id (from the legacy stack output)"
}

variable "eip_allocation_id" {
  type        = string
  description = "Existing Elastic IP allocation id (from the legacy stack output)"
}

variable "eip_association_id" {
  type        = string
  description = "Existing Elastic IP association id (from the legacy stack output)"
}

variable "active_color" {
  type        = string
  description = "Which instance receives traffic: blue or green"
  default     = "blue"

  validation {
    condition     = contains(["blue", "green"], var.active_color)
    error_message = "active_color must be blue or green."
  }
}
