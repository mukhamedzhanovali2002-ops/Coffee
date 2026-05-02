output "server_public_ip" {
  value       = aws_instance.coffeehouse_server.public_ip
  description = "Public IP address of the deployed server"
}

output "server_instance_id" {
  value       = aws_instance.coffeehouse_server.id
  description = "Instance ID"
}
