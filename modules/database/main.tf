#Subnet group: Tell RDS which private subnets it may use

resource "aws_db_subnet_group" "this" {
  name       = "${var.name_prefix}-db-subnets"
  subnet_ids = var.private_subnet_ids
  tags       = merge(var.tags, { Name = "${var.name_prefix}-db-subnets" })
}

#RDS MySQL instance
resource "aws_db_instance" "this" {
  identifier     = "${var.name_prefix}-db"
  engine         = "MySQL"
  engine_version = var.engine_version
  instance_class = var.instance_class
  db_name        = var.db_name

  #Storage : gp3, encrypted at est 
  allocated_storage = var.allocated_storage
  storage_type      = "gp3"
  storage_encrypted = true

  #Networking : Private only behin data base secruity group
  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [var.db_sg_id]
  publicly_accessible    = false
  multi_az               = var.multi_az

  #Credentials, RDS generates the password and keeps it in Secrets manager
  username                    = "dbadmin"
  manage_master_user_password = true

  #Backups and protection
  backup_retention_period   = var.backup_retention_days
  copy_tags_to_snapshot     = true
  deletion_protection       = var.deletion_protection
  skip_final_snapshot       = var.skip_final_snapshot
  final_snapshot_identifier = var.skip_final_snapshot ? null : "${var.name_prefix}-db-final"


  #Patching
  auto_minor_version_upgrade = true

  tags = merge(var.tags, { Name = "${var.name_prefix}-db" })

}