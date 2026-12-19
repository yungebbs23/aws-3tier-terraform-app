variable "aws_region" {
  description = "The AWS region to deploy resources in"
  type        = string
  default     = "us-east-2"
}

variable "project_name" {
  description = "Short project name, used in resource names"
  type        = string
  default     = "three-tier"

  validation {
    condition     = can(regex("^[a-z0-9-]{3,20}$", var.project_name))
    error_message = "Use 3-20 lowercase letters, numbers or hyphens."
  }
}

#Allows a $80/usd budget per month alert before alerting the email
variable "budget_limit_usd" {
  description = "The maximum monthly budget limit in USD"
  type        = number
  default     = 80
}

#terraform makes me supply my email so it never ends up in the codebase.
variable "alert_email" {
  description = "Email address to send budget alerts to"
  type        = string
}

variable "github_repo" {
  description = "Github repository allowed to deploy, as owner  format: owner@owner-i/repo@repo-id" 
  type        = string
  default     = "yungebbs23@75924353/aws-3tier-terraform-app@1487710113"

}

