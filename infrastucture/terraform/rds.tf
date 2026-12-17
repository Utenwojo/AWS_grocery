# Create a DB subnet group using existing subnets
resource "aws_db_subnet_group" "default" {
  name       = "${var.project_name}-db-subnet-group"
  subnet_ids = data.aws_subnets.default.ids
  tags = {
    Name = "${var.project_name}-db-subnet-group"
  }
}

# Create PostgreSQL RDS instance
resource "aws_db_instance" "postgres" {
  identifier        = "${var.project_name}-postgres"
  engine            = "postgres"
  instance_class    = var.db_instance_class
  allocated_storage = var.db_allocated_storage
  storage_type      = "gp3"
  storage_encrypted = true
  db_name           = var.db_name
  username          = var.db_username
  password          = var.db_password
  #run before terraform plan - $env:TF_VAR_db_password = "YOUR_SECURE_PASSWORD"
  db_subnet_group_name = aws_db_subnet_group.default.name
  vpc_security_group_ids = [
    data.aws_security_group.rds.id
  ]
  publicly_accessible = false

  # Test deployment settings
  multi_az                   = false
  backup_retention_period    = 0
  deletion_protection        = false
  skip_final_snapshot        = true
  auto_minor_version_upgrade = true
  tags = {
    Name = "${var.project_name}-postgres"
  }
}