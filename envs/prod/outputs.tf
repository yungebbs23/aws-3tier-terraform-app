output "vpc_id" {
  description = "The ID of the dev VPC created"
  value       = module.network.vpc_id
}

output "availability_zones" {
  description = "The availability zones in use"
  value       = module.network.availability_zones
}

output "public_subnet_ids" {
  description = "The IDs of the public subnets"
  value       = module.network.public_subnet_ids
}

output "private_subnet_ids" {
  description = "The IDs of the private subnets"
  value       = module.network.private_subnet_ids
}

output "nat_public_ips" {
  description = "The public IPs of the NAT Gateways (allows outbound traffic)"
  value       = module.network.nat_public_ips
}

output "security_group_ids" {
  description = "Security group IDs by tier"
  value = {
    alb = module.security.alb_sg_id
    app = module.security.app_sg_id
    db  = module.security.db_sg_id
  }
}

output "asg_name" {
  description = "Name of the app Auto Scaling Group"
  value       = module.compute.asg_name

}

output "app_url" {
  description = "Open this in your browser"
  value       = "http://${module.alb.alb_dns_name}"
}

output "db_address" {
  description = "Daatabase hostname (reachable only from app servers)"
  value       = module.database.db_address

}

output "db_secret_arn" {
  description = "Where the database credentials are stored"
  value       = module.database.db_secret_arn

}