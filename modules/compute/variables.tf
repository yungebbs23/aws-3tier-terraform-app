variable "name_prefix" {
  description = "Prefix for resource names"
  type        = string
}

variable "environment" {
  description = "Environment name, shown on the web page"
  type        = string

}
variable "private_subnet_ids" {
  description = "Private subnets to launch instances into (One per AZ)"
  type        = list(string)
}

variable "app_sg_id" {
  description = "Secrutiy group ID for the app servers"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "min_size" {
  description = "Minimum number of instances"
  type        = number
  default     = 1
}

variable "max_size" {
  description = "Maximum number of instances"
  type        = number
  default     = 3
}

variable "desired_capacity" {
  description = "Number of instances to run normally"
  type        = number
  default     = 2
  validation {
    condition     = var.desired_capacity >= var.min_size && var.desired_capacity <= var.max_size
    error_message = "desired_capcity must be between min_size and max_size"
  }
}

variable "tags" {
  description = "tags to apply to all resources, including launched instances"
  type        = map(string)
  default     = {}
}

variable "target_group_arns" {
  description = "Load balancer target groups to register instancs with(empty = no load balancer )"
  type        = list(string)
  default     = []
}

variable "db_secret_arn" {
  description = "Secret Manager ARN the app may read (null = no database access)"
  type        = string
  default     = "null"
}

variable "enable_db_access" {
  description = "Give the app role permission to read the database secret"
  type        = bool
  default     = false

}