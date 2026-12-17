# General variables
variable "aws_region" {
  description = "AWS deployment region"
  type        = string
  default     = "eu-central-1"
}

variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
  default     = "terraform-test"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "test"
}

# Using existing security groups for EC2 and RDS
variable "ec2_security_group_id" {
  description = "Existing security group ID for EC2"
  type        = string
}

variable "rds_security_group_id" {
  description = "Existing security group ID for RDS"
  type        = string
}

# EC2 configuration
variable "ec2_instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "ec2_key_name" {
  description = "Name of an existing AWS EC2 key pair"
  type        = string
}

# RDS configuration
variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "db_name" {
  description = "Initial PostgreSQL database name"
  type        = string
  default     = "testdb"
}

variable "db_username" {
  description = "RDS master username"
  type        = string
  default     = "dbadmin"
}

variable "db_password" {
  description = "RDS master password"
  type        = string
  sensitive   = true
}

variable "db_allocated_storage" {
  description = "RDS allocated storage in GB"
  type        = number
  default     = 20
}