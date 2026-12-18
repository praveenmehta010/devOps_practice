resource "aws_security_group" "jenkins_sg" {
  name        = "jenkins-server-sg"
  description = "Security group for Jenkins EC2"
  vpc_id      = var.vpc_id

  tags = {
    Name    = "jenkins-server-sg"
    Project = "devOps_practice"
  }
}

resource "aws_vpc_security_group_ingress_rule" "jenkins_ssh" {
  security_group_id = aws_security_group.jenkins_sg.id
  cidr_ipv4         = var.admin_cidr

  from_port   = 22
  to_port     = 22
  ip_protocol = "tcp"

  description = "SSH access from administrator"
}

resource "aws_vpc_security_group_ingress_rule" "jenkins_ui" {
  security_group_id = aws_security_group.jenkins_sg.id
  cidr_ipv4         = var.admin_cidr

  from_port   = 8080
  to_port     = 8080
  ip_protocol = "tcp"

  description = "Jenkins UI access from administrator"
}

resource "aws_vpc_security_group_egress_rule" "jenkins_outbound" {
  security_group_id = aws_security_group.jenkins_sg.id
  cidr_ipv4         = "0.0.0.0/0"

  ip_protocol = "-1"

  description = "Allow outbound traffic"
}
