output "vpc_cidr" {
  description = "The CIDR block for the VPC"
  value       = aws_vpc.this.cidr_block
}

output "vpc_id" {
  description = "The ID of the VPC"
  value       = aws_vpc.this.id
}
output "availability_zones" {
  description = "The availability zones in use"
  value       = local.azs
}

output "public_subnet_ids" {
  description = "The IDs of the public subnets(ALB and NAT Gateway will be deployed here)"
  value       = [for subnet in aws_subnet.public : subnet.id]
}

output "private_subnet_ids" {
  description = "The IDs of  the private subnets (EC2 and RDS)"
  value       = [for subnet in aws_subnet.private : subnet.id]
}
output "public_route_table_id" {
  description = "The IDs of the public route tables"
  value       = aws_route_table.public.id
}
output "nat_gateway_ids" {
  description = "The IDs of the NAT Gateways"
  value       = [for nat in aws_nat_gateway.this : nat.id]
}

output "nat_public_ips" {
  description = "The public IPs of the NAT Gateways (allows outbound traffic)"
  value       = [for nat in aws_nat_gateway.this : nat.public_ip]
}

output "private_route_table_ids" {
  description = "The IDs of the private route tables"
  value       = [for rt in aws_route_table.private : rt.id]
}