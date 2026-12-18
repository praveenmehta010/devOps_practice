output "jenkins_instance_id" {
  description = "Jenkins EC2 instance ID"
  value       = aws_instance.jenkins_server.id
}

output "jenkins_public_ip" {
  description = "Jenkins EC2 public IP"
  value       = aws_instance.jenkins_server.public_ip
}

output "jenkins_private_ip" {
  description = "Jenkins EC2 private IP"
  value       = aws_instance.jenkins_server.private_ip
}

output "jenkins_url" {
  description = "Jenkins dashboard URL"
  value       = "http://${aws_instance.jenkins_server.public_ip}:8080"
}
