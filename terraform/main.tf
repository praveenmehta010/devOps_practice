terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Configure the AWS Provider
provider "aws" {
  region  = "ap-south-1"
  profile = "devOps_practice"
}

# Create a VPC
resource "aws_vpc" "project_vpc" {
  cidr_block = "10.20.0.0/16"

  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "devOps_practice-vpc"
  }
}

# Create Output
output "vpc_id" {
  description = "ID of our project VPC"
  value       = aws_vpc.project_vpc.id
}

output "vpc_cidr" {
  description = "CIDR block of our project VPC"
  value       = aws_vpc.project_vpc.cidr_block
}

output "public_subnet_id" {
  description = "ID of our project public subnet"
  value       = aws_subnet.public_subnet.id
}

# output for Server
output "ec2_instance_id" {
  description = "ID of our EC2 instance"
  value       = aws_instance.web_server.id
}

output "ec2_public_ip" {
  description = "Public IP address of our EC2 instance"
  value       = aws_instance.web_server.public_ip
}

output "ec2_public_dns" {
  description = "Public DNS name of our EC2 instance"
  value       = aws_instance.web_server.public_dns
}

output "ec2_private_ip" {
  description = "Private IP address of our EC2 instance"
  value       = aws_instance.web_server.private_ip
}

# Create Subnet

resource "aws_subnet" "public_subnet" {
  vpc_id            = aws_vpc.project_vpc.id
  cidr_block        = "10.20.1.0/24"
  availability_zone = "ap-south-1a"

  map_public_ip_on_launch = true

  tags = {
    Name = "devOps_practice-public-subnet"
  }
}


# Internet Gateway
resource "aws_internet_gateway" "project_igw" {
  vpc_id = aws_vpc.project_vpc.id

  tags = {
    Name = "devOps_practice-igw"
  }
}

# Public Route Table
resource "aws_route_table" "public_route_table" {
  vpc_id = aws_vpc.project_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.project_igw.id
  }

  tags = {
    Name = "devOps_practice-public-rt"
  }
}

# Associate Route Table with Subnet
resource "aws_route_table_association" "public_subnet_association" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_route_table.id
}


# Security Group
resource "aws_security_group" "web_sg" {
  name        = "devOps_practice-web-sg"
  description = "Security group for our web server"
  vpc_id      = aws_vpc.project_vpc.id

  tags = {
    Name = "devOps_practice-web-sg"
  }
}

# Allow SSH only from our IP
resource "aws_vpc_security_group_ingress_rule" "allow_ssh" {
  security_group_id = aws_security_group.web_sg.id

  cidr_ipv4   = var.admin_cidr
  from_port   = 22
  to_port     = 22
  ip_protocol = "tcp"

  description = "SSH access from administrator IP"
}

# Allow HTTP from anywhere
resource "aws_vpc_security_group_ingress_rule" "allow_http" {
  security_group_id = aws_security_group.web_sg.id

  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 80
  to_port     = 80
  ip_protocol = "tcp"

  description = "Public website access"
}

# Allow HTTP from anywhere to fastapi application
#resource "aws_vpc_security_group_ingress_rule" "allow_http_fastapi" {
#  security_group_id = aws_security_group.web_sg.id
#  cidr_ipv4         = "0.0.0.0/0"
#  from_port         = 8000
#  to_port           = 8000
#  ip_protocol       = "tcp"

#  description = "public website access for fastapi application"
#}

# Allow outbound traffic
resource "aws_vpc_security_group_egress_rule" "allow_all_outbound" {
  security_group_id = aws_security_group.web_sg.id

  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"

  description = "Allow outbound IPv4 traffic"
}


# Create EC2 Instance
resource "aws_instance" "web_server" {
  ami           = "ami-03e774e57598ff6d2"
  instance_type = "t3.micro"

  subnet_id              = aws_subnet.public_subnet.id
  vpc_security_group_ids = [aws_security_group.web_sg.id]
  key_name               = "devOps_practice-key"

  tags = {
    Name = "devOps_practice-web-server"
  }
}
