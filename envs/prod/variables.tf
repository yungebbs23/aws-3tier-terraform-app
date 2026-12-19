variable "aws_region" {
  description = "The AWS region to deploy resources in(must match aws project region)"
  type        = string
}

variable "project_name" {
  description = "Short project name, used in resource names"
  type        = string


  validation {
    condition     = can(regex("^[a-z0-9-]{3,20}$", var.project_name))
    error_message = "Use 3-20 lowercase letters, numbers or hyphens."
  }
}

variable "environment" {
  description = "The environment name "
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev,staging or prod."
  }
}

variable "vpc_cidr" {
  description = "The CIDR block for the VPC"
  type        = string
}

variable "public_subnet_cidrs" {
  description = "The CIDR block for the public subnet"
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "The CIDR block for the private subnet"
  type        = list(string)
}

variable "enable_nat_gateway" {
  description = "Create a NAT Gateway so private subnets can access the internet"
  type        = bool
  default     = true
}

variable "single_nat_gateway" {
  description = "true = one shared NAT gateway (cheaper, for dev); false = one per AZ (resilient, for prod)"
  type        = bool
  default     = true
}

variable "app_port" {
  description = "Port the application listens on"
  type        = number
}

variable "db_port" {
  description = "Database Port"
  type        = number
}

variable "instance_type" {
  description = "EC2 instance type for app serveres"
  type        = string
}

variable "asg_min_size" {
  description = "Minimum app instances"
  type        = number
}

variable "asg_max_size" {
  description = "Maximum app instances"
  type        = number
}

variable "asg_desired_capacity" {
  description = "Normal number of app instances"
  type        = number

}

variable "db_deletion_protection" {
  description = "Block deletion of the database"
  type        = bool

}

variable "db_skip_final_snapshot" {
  description = "Skip the final snapshot when the database is deleted "
  type        = bool

}

variable "db_backup_retention_days" {
  description = "Days of automated database backups"
  type        = number

}

variable "db_instance_class" {
  description = "RDS instance size "
  type        = string

}
variable "db_multi_az" {
  description = "Run a standby database in a second AZ"
  type        = bool

}
