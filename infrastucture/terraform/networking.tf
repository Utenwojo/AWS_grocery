# Retrieve existing default VPC
data "aws_vpc" "default" {
  default = true
}

# Retrieve all existing subnets in the default VPC

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# Retrieve details for each subnet, including its Availability Zone
data "aws_subnet" "default" {
  for_each = toset(data.aws_subnets.default.ids)

  id = each.value
}

# Select exactly one subnet per Availability Zone for the ALB
locals {
  alb_subnet_ids = [
    for az in sort(distinct([
      for subnet in values(data.aws_subnet.default) :
      subnet.availability_zone if subnet.default_for_az
    ])) :

    one([
      for subnet_id, subnet in data.aws_subnet.default :
      subnet_id
      if subnet.availability_zone == az && subnet.default_for_az
    ])
  ]
}

# Retrieve existing EC2 security group
data "aws_security_group" "ec2" {
  id = var.ec2_security_group_id
}

# Retrieve existing RDS security group
data "aws_security_group" "rds" {
  id = var.rds_security_group_id
}

# Create new ALB security group
resource "aws_security_group" "alb" {
  name        = "${var.project_name}-alb-sg"
  description = "Security group for Application Load Balancer"
  vpc_id      = data.aws_vpc.default.id

  tags = {
    Name = "${var.project_name}-alb-sg"
  }
}

# Allow HTTP traffic from the internet
resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb.id
  description       = "Allow HTTP traffic from internet"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80

  cidr_ipv4 = "0.0.0.0/0"
}

# Allow outbound traffic from ALB to EC2
resource "aws_vpc_security_group_egress_rule" "alb_to_ec2" {
  security_group_id = aws_security_group.alb.id

  description                  = "Allow HTTP traffic to EC2"
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
  referenced_security_group_id = data.aws_security_group.ec2.id
}
