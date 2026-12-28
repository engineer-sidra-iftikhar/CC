output "gateway_public_ip" { value = module.gateway.public_ip }
output "backend_private_ips" { value = module.backends.private_ips }
output "backend_public_ips" { value = module.backends.public_ips }
output "cert_validity_days" { value = var.cert_validity_days }
