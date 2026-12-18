variable "name_prefix" {
  description = "Prefix for resource names"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnets for the database (atleast 2 AZs, Required by the RDS)"
  type        = list(string)
}

variable "db_sg_id" {
  description = "Security group for the database"
  type        = string

}

variable "db_name" {
  description = "Name of the initial database to create"
  type        = string
  default     = "appdb"

}

variable "engine_version" {
  description = "MySql major Version"
  type        = string
  default     = "8.4"
}

variable "instance_class" {
  description = "RDS instance size"
  type        = string
  default     = "db.t4g.micro"
}
variable "allocated_storage" {
  description = "stroage in GB"
  type        = number
  default     = 20

}

variable "multi_az" {
  description = "run a standby copy in a second AZ with automatic failure"
  type        = bool
  default     = false
}

variable "backup_retention_days" {
  description = "Days of automated backups to keep"
  type        = number
  default     = 1
}

#Safe Defaults ; a module should protect data unless told otherwise
variable "deletion_protection" {
  description = "Block deletion of the database"
  type        = bool
  default     = true
}

variable "skip_final_snapshot" {
  description = "Skip taking a snapshot when the database is deleted"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Extra tags for all resources"
  type        = map(string)
  default     = {}
}