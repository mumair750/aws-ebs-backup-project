# Security Group
resource "aws_security_group" "backup_sg" {
  name_prefix = "${var.project_name}-sg-"
  description = "Security group for backup instances"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.project_name}-sg"
    Environment = var.environment
  }
}

# Data source for Amazon Linux 2 AMI
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Key Pair
resource "aws_key_pair" "backup_key" {
  key_name   = "${var.project_name}-key"
  public_key = file("~/.ssh/id_rsa.pub")
}

# EC2 Instances
resource "aws_instance" "backup_instances" {
  count         = var.instance_count
  ami           = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type
  key_name      = aws_key_pair.backup_key.key_name
  availability_zone = var.availability_zones[count.index % length(var.availability_zones)]

  vpc_security_group_ids = [aws_security_group.backup_sg.id]

  tags = {
    Name        = "${var.project_name}-instance-${count.index + 1}"
    Environment = var.environment
    AZ          = var.availability_zones[count.index % length(var.availability_zones)]
    Instance-ID = count.index + 1
  }

  user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install -y python3 pip
    pip3 install boto3
    echo "Instance ${count.index + 1} is ready" > /tmp/status.txt
  EOF
}