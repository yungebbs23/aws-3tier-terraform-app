aws_region   = "us-east-2"
project_name = "three-tier"
environment  = "prod"

#Network, Sperrate range from Dev so VPC could be peered later on
vpc_cidr             = "10.1.0.0/16"
public_subnet_cidrs  = ["10.1.1.0/24", "10.1.2.0/24"]
private_subnet_cidrs = ["10.1.11.0/24", "10.1.12.0/24"]


#High Availability: A NAT gateway per AZ
enable_nat_gateway = true
single_nat_gateway = false

app_port = 80
db_port  = 3306


#Compute must have atleast one instance per AZ
instance_type        = "t3.micro" #Real production would be a higher size, but for this project we will stick with t3
asg_min_size         = 2
asg_max_size         = 4
asg_desired_capacity = 2


#Database; multi-az, protected with a real backup window
db_instance_class        = "db.t4g.micro"
db_multi_az              = true
db_deletion_protection   = true
db_skip_final_snapshot   = false
db_backup_retention_days = 7

