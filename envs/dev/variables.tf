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