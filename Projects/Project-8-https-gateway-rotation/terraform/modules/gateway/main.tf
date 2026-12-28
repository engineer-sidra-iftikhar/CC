variable "ami_id" { type = string }
variable "instance_type" { type = string }
variable "subnet_id" { type = string }
variable "sg_id" { type = string }
variable "key_name" { type = string }

resource "aws_instance" "gateway" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [var.sg_id]
  key_name               = var.key_name

  metadata_options { http_tokens = "required" }
  root_block_device { encrypted = true }
  lifecycle { ignore_changes = [ami] }

  tags        = { Name = "project8-gateway", Role = "gateway" }
  volume_tags = { Name = "project8-gateway", Project = "project8" }
}

output "public_ip" { value = aws_instance.gateway.public_ip }
