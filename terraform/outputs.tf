output "public_ip" {
  value       = aws_instance.builder.public_ip
  description = "Public IP of the EC2 instance"
}

output "ssh_private_key_path" {
  value       = local_file.private_key.filename
  description = "Path to the generated private SSH key (read it with: terraform output -raw ssh_private_key_path)"
  sensitive   = true
}

output "ssh_key_name" {
  value       = aws_key_pair.builder_key.key_name
  description = "Name of the AWS SSH key pair"
}

output "security_group_id" {
  value       = aws_security_group.builder.id
  description = "ID of the security group"
}

output "allowed_cidr" {
  value       = local.my_cidr
  description = "The only address that can reach SSH and the application port"
}

output "ssh_command" {
  value       = "ssh -i ${local_file.private_key.filename} ec2-user@${aws_instance.builder.public_ip}"
  description = "Command to log in"
  sensitive   = true
}
