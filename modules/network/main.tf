#Look Up AZs at plan, also filter out local zones
data "aws_availability_zones" "available" {
  state = "available"
  filter {
    name   = "opt-in-status"
    values = ["opt-in-not-required"]
  }
}

locals {
    az_count = length(var.public_subnet_cidrs)
    azs = slice(data.aws_availability_zones.available.names, 0, local.az_count)
#Turn CIDR blocks into a map of availability zone to CIDR block for public and private subnets
    public_subnet_cidrs = {for i, cidr in var.public_subnet_cidrs : local.azs[i] => cidr}
    private_subnet_cidrs = {for i, cidr in var.private_subnet_cidrs : local.azs[i] => cidr}

}

#VPC With rds and vpc endpoints
resource "aws_vpc" "this" {
    cidr_block = var.vpc_cidr

    enable_dns_support   = true
    enable_dns_hostnames = true

    tags = merge(var.tags, {
        Name = "${var.name_prefix}-vpc"
    })
}
#Create and lockdown default security group
resource "aws_default_security_group" "this" {
    vpc_id = aws_vpc.this.id

        tags = merge(var.tags, {
            Name = "${var.name_prefix}-default-sg-locked"
        })
    }

#internet Gateway for public subnets
resource "aws_internet_gateway" "this" {
    vpc_id = aws_vpc.this.id

    tags = merge(var.tags, {
        Name = "${var.name_prefix}-igw"
    })
}

#Subnets, public will be used for the ALB and NAT Gateway
#Launch stays false so nothing is launched in the public subnets, only the ALB and NAT Gateway will be deployed here.
resource "aws_subnet" "public" {
    for_each = local.public_subnet_cidrs

    vpc_id                  = aws_vpc.this.id
    cidr_block              = each.value
    availability_zone       = each.key
    map_public_ip_on_launch = true

    tags = merge(var.tags, {
        Name = "${var.name_prefix}-public-${each.key}"
    })
}

#Private subnets will be used for the EC2 instances and RDS database, no public IPs will be assigned to these subnets.
resource "aws_subnet" "private" {
    for_each = local.private_subnet_cidrs

    vpc_id                  = aws_vpc.this.id
    cidr_block              = each.value
    availability_zone       = each.key

    tags = merge(var.tags, {
        Name = "${var.name_prefix}-private-${each.key}"
    })
}

#Public route table for the public subnets, will be used by NAT Gateway
resource "aws_route_table" "public" {
    vpc_id = aws_vpc.this.id

    tags = merge(var.tags, {
        Name = "${var.name_prefix}-public-rt"
    })
}

#Serperate route for resources, makes easier to add or change later on
resource "aws_route" "public_internet" {
    route_table_id         = aws_route_table.public.id
    destination_cidr_block = "0.0.0.0/0"
    gateway_id             = aws_internet_gateway.this.id
}

resource "aws_route_table_association" "public" {
    for_each = aws_subnet.public

    subnet_id      = each.value.id
    route_table_id = aws_route_table.public.id
}