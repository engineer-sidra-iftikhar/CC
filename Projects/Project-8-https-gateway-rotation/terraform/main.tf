data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

resource "aws_key_pair" "admin" {
  key_name   = "project8-key"
  public_key = file(var.public_key_path)
}

module "network" {
  source     = "./modules/network"
  admin_cidr = var.admin_cidr
}

module "gateway" {
  source        = "./modules/gateway"
  ami_id        = data.aws_ami.ubuntu.id
  instance_type = var.gateway_instance_type
  subnet_id     = module.network.gateway_subnet_id
  sg_id         = module.network.gateway_sg_id
  key_name      = aws_key_pair.admin.key_name
}

module "backends" {
  source    = "./modules/backends"
  backends  = var.backends
  ami_id    = data.aws_ami.ubuntu.id
  subnet_id = module.network.backend_subnet_id
  sg_id     = module.network.backend_sg_id
  key_name  = aws_key_pair.admin.key_name
}
