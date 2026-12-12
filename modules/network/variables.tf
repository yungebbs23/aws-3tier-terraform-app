variable "name_prefix" {
  description = "Prefix for resource names tags"
  type        = string
}
variable "vpc_cidr" {
  description = "The CIDR block for the VPC"
  type        = string

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "The VPC CIDR block must be a valid IPv4 CIDR Block."
  }
}

variable "public_subnet_cidrs" {
  description = "The CIDR block for the public subnet one per Availability zone (min 2 for high availability)"
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_cidrs) >= 2
    error_message = "Provide atleast 2 public subnets, enables the ability deploy resources in multiple availability zones for high availability."
  }
}

variable "private_subnet_cidrs" {
  description = "Must match the same number of entries as our public subnets, one per Availability zone (min 2 for high availability)"
  type        = list(string)

  validation {
    condition     = length(var.private_subnet_cidrs) == length(var.public_subnet_cidrs)
    error_message = "The number of private subnets must match the number of public subnets."
  }
}

variable "tags" {
  description = "A map of tags to add to all resources"
  type        = map(string)
  default     = {}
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


