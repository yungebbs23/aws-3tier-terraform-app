#Security groups(empty shells, rules are defined seperately below)
resource "aws_security_group" "alb" {
  # checkov:skip=CKV2_AWS_5:Attached in other modules (alb, compute, database) via outputs; Checkov scans modules in isolation and cannot see this.
  name        = "${var.name_prefix}-alb-sg"
  description = "Application load Balancer: HTTP from the internet"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-alb-sg", Tier = "public"
  })
}

resource "aws_security_group" "app" {
  # checkov:skip=CKV2_AWS_5:Attached in other modules (alb, compute, database) via outputs; Checkov scans modules in isolation and cannot see this.
  name        = "${var.name_prefix}-app-sg"
  description = "Application: traffic from the alb only"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-app-sg", Tier = "app"
  })
}

resource "aws_security_group" "db" {
  # checkov:skip=CKV2_AWS_5:Attached in other modules (alb, compute, database) via outputs; Checkov scans modules in isolation and cannot see this.
  name        = "${var.name_prefix}-db-sg"
  description = "Database: traffic from the app only"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-db-sg", Tier = "data"

  })
}


#ALB RULES, Public HTTP. HTTPS With a certificate is recommended for production enhancement. 
resource "aws_vpc_security_group_ingress_rule" "alb_http_in" {
  security_group_id = aws_security_group.alb.id
  description       = "Http from the internet"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "0.0.0.0/0"
}

#ALB can ONLY forward traffic to the app servers. 
resource "aws_vpc_security_group_egress_rule" "alb_to_app" {
  security_group_id            = aws_security_group.alb.id
  description                  = "Allow ALB to talk to the app"
  ip_protocol                  = "tcp"
  from_port                    = var.app_port
  to_port                      = var.app_port
  referenced_security_group_id = aws_security_group.app.id
}


#Applicaiton Rules. no SSH Port, access through SSM Session Manager.
resource "aws_vpc_security_group_ingress_rule" "app_from_alb" {
  security_group_id            = aws_security_group.app.id
  description                  = "App traffic from the ALB"
  ip_protocol                  = "tcp"
  from_port                    = var.app_port
  to_port                      = var.app_port
  referenced_security_group_id = aws_security_group.alb.id
}

#HTTPS out through the NAT gateway: AWS APIS, package updagtes, etc.
resource "aws_vpc_security_group_egress_rule" "app_https_out" {
  security_group_id = aws_security_group.app.id
  description       = "Allow the app to talk to the NAT gateway"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "app_to_db" {
  security_group_id            = aws_security_group.app.id
  description                  = "Allow the app to talk to the database"
  ip_protocol                  = "tcp"
  from_port                    = var.db_port
  to_port                      = var.db_port
  referenced_security_group_id = aws_security_group.db.id
}


#Database Rules. Only app servers can reach the database, no outbound rules.
resource "aws_vpc_security_group_ingress_rule" "db_from_app" {
  security_group_id            = aws_security_group.db.id
  description                  = "Database traffic from app servers"
  ip_protocol                  = "tcp"
  from_port                    = var.db_port
  to_port                      = var.db_port
  referenced_security_group_id = aws_security_group.app.id
}