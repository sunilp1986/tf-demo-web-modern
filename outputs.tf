output "green_instance_id" {
  value = module.web_green.id
}

output "green_public_ip" {
  description = "Direct IP of the green instance, for testing before cutover"
  value       = module.web_green.public_ip
}

output "elastic_ip" {
  value = aws_eip.web.public_ip
}

output "active_color" {
  value = var.active_color
}
