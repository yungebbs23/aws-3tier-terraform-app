variable "name_prefix" {
  description = "Prefix for resource names tags"
  type        = string
}

variable "vpc_id" {
  description = "VPC for the target group"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnets for the ALB(at least 2 AZs)"
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_ids) >= 2
    error_message = "An ALB needs subnets in atleast 2 availability zones"
  }

}

variable "alb_sg_id" {
  description = "Security group for the ALB"
  type        = string

}

variable "app_port" {
  description = "Port the app instances listen on"
  type        = number
  default     = 80
}

variable "health_check_path" {
  description = "Path the ALB requests to check that an instance is healthy"
  type        = string
  default     = "/"
}

variable "tags" {
  description = "Extra tags for all resources"
  type        = map(string)
  default     = {}
}