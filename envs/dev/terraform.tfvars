aws_region           = "us-east-2"
project_name         = "three-tier"
environment          = "dev"
vpc_cidr             = "10.0.0.0/16"
public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidrs = ["10.0.11.0/24", "10.0.12.0/24"]
#Leaving gaps in the public and private networks allow room to add subnets later on without re numbering.


enable_nat_gateway = true
single_nat_gateway = true

app_port = 80
db_port  = 3306 #MySQL

instance_type        = "t3.micro"
asg_max_size         = 3
asg_min_size         = 1
asg_desired_capacity = 2 #One per AZ

db_instance_class        = "db.t4g.micro"
db_multi_az              = false #dev: Single az to save cost, Prod would use true 
db_deletion_protection   = false #Dev, easy teardown
db_skip_final_snapshot   = false
db_backup_retention_days = 1