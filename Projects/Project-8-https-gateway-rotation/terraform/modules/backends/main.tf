variable "backends" { type = map(object({ instance_type = string })) }
variable "ami_id" { type = string }
variable "subnet_id" { type = string }
variable "sg_id" { type = string }
variable "key_name" { type = string }

resource "aws_instance" "backend" {
  for_each               = var.backends
  ami                    = var.ami_id
  instance_type          = each.value.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [var.sg_id]
  key_name               = var.key_name

  metadata_options { http_tokens = "required" }
  root_block_device { encrypted = true }
  lifecycle { ignore_changes = [ami] }

  tags        = { Name = "project8-${each.key}", Role = each.key }
  volume_tags = { Name = "project8-${each.key}", Project = "project8" }
}

output "private_ips" { value = { for k, v in aws_instance.backend : k => v.private_ip } }
output "public_ips" { value = { for k, v in aws_instance.backend : k => v.public_ip } }
