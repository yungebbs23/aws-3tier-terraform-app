variable "name_prefix" {
  description = "Prefix for naming resources"
  type        = string

}

variable "vpc_id" {
  description = "The ID of the VPC the security group belongs to"
  type        = string
}

variable "app_port" {
  description = "The port the application listens on"
  type        = number
  default     = 80

  validation {
    condition     = var.app_port > 0 && var.app_port < 65536
    error_message = "The app_port must be a valid port number between 1 and 65535."
  }
}

variable "db_port" {
  description = "Port the database listens on (3306 for MYSql, 5432 for postgresql)"
  type        = number
  default     = 3306
}

variable "tags" {
  description = "A map of tags to assign to every resource in this module"
  type        = map(string)
  default     = {}
}