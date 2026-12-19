#Look Up AZs at plan, also filter out local zones
data "aws_availability_zones" "available" {
  # checkov:skip=CKV_AWS_394:Only the first Nzones are used via slice(), so a newly added, az does not change which zone is selected
  state = "available"
  filter {
    name   = "opt-in-status"
    values = ["opt-in-not-required"]
  }
}

locals {
  az_count = length(var.public_subnet_cidrs)
  azs      = slice(data.aws_availability_zones.available.names, 0, local.az_count)
  #Turn CIDR blocks into a map of availability zone to CIDR block for public and private subnets
  public_subnet_cidrs  = { for i, cidr in var.public_subnet_cidrs : local.azs[i] => cidr }
  private_subnet_cidrs = { for i, cidr in var.private_subnet_cidrs : local.azs[i] => cidr }
  # Which AZs get a NAT gateway:
  #   single_nat_gateway = true  -> only the first AZ
  #   single_nat_gateway = false -> every AZ
  #   enable_nat_gateway = false -> none
  nat_azs = var.enable_nat_gateway ? (var.single_nat_gateway ? [local.azs[0]] : local.azs) : []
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
  map_public_ip_on_launch = false

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-public-${each.key}"
  })
}

#Private subnets will be used for the EC2 instances and RDS database, no public IPs will be assigned to these subnets.
resource "aws_subnet" "private" {
  for_each = local.private_subnet_cidrs

  vpc_id            = aws_vpc.this.id
  cidr_block        = each.value
  availability_zone = each.key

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
#Outbound Access for private subnets, each nat will need a static ip address, so we will create an elastic ip for each nat gateway.  If single_nat_gateway is true, only one elastic ip will be created and shared by all private subnets.
resource "aws_eip" "nat" {
  for_each = toset(local.nat_azs)

  domain = "vpc"

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-nat-${each.key}"
  })

  #Only usable once the internet gateway is created, depends_on ensures of this.
  depends_on = [aws_internet_gateway.this]
}

#NAT sits in a public subnet so it can reach the internet
resource "aws_nat_gateway" "this" {
  for_each = toset(local.nat_azs)

  allocation_id = aws_eip.nat[each.key].id
  subnet_id     = aws_subnet.public[each.key].id

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-nat-${each.key}"
  })

  #Only usable once the internet gateway is created, depends_on ensures of this.
  depends_on = [aws_internet_gateway.this]
}

#Private routing per AZ, with a single nat that points to the same gateway.
#with per AZ nat, each private subnet will point to its own nat gateway, failure doesnt crash system.
resource "aws_route_table" "private" {
  for_each = local.private_subnet_cidrs

  vpc_id = aws_vpc.this.id

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-private-rt-${each.key}"
  })
}

resource "aws_route" "private_nat" {
  for_each = var.enable_nat_gateway ? aws_route_table.private : {}

  route_table_id         = each.value.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_nat_gateway.this[var.single_nat_gateway ? local.azs[0] : each.key].id
}

resource "aws_route_table_association" "private" {
  for_each = aws_subnet.private

  subnet_id      = each.value.id
  route_table_id = aws_route_table.private[each.key].id
}
