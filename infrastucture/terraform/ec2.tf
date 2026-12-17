# Use the latest Amazon Linux 2023 AMI
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Create EC2 instance
resource "aws_instance" "web" {
  ami           = data.aws_ami.amazon_linux.id
  instance_type = var.ec2_instance_type

  # Use an existing subnet in the default VPC
  subnet_id = local.alb_subnet_ids[0]

  # Existing security group
  vpc_security_group_ids = [
    data.aws_security_group.ec2.id
  ]

  key_name = var.ec2_key_name

  # Use public IP 
  associate_public_ip_address = true

  # Install web server (copied from AWS cloud course on Udemy)
  user_data = <<-EOF
    #!/bin/bash
    # Use this for your user data (script from top to bottom)
    # install httpd (Linux 2 version)
    yum update -y
    yum install -y httpd
    systemctl start httpd
    systemctl enable httpd
    echo "<h1>Hello World from $(hostname -f)</h1>" > /var/www/html/index.html
  EOF

  tags = {
    Name = "${var.project_name}"
  }
}