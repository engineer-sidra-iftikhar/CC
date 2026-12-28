variable "admin_cidr" { type = string }

data "aws_availability_zones" "up" { state = "available" }

resource "aws_vpc" "this" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  tags                 = { Name = "project8-vpc" }
}

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id
  tags   = { Name = "project8-igw" }
}

resource "aws_subnet" "this" {
  for_each                = { gateway = "10.0.1.0/24", backend = "10.0.2.0/24" }
  vpc_id                  = aws_vpc.this.id
  cidr_block              = each.value
  availability_zone       = data.aws_availability_zones.up.names[0]
  map_public_ip_on_launch = true
  tags                    = { Name = "project8-${each.key}-subnet" }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.this.id
  }
  tags = { Name = "project8-rt" }
}

resource "aws_route_table_association" "this" {
  for_each       = aws_subnet.this
  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

resource "aws_security_group" "gateway" {
  name        = "project8-gateway-sg"
  description = "Public HTTP/HTTPS, admin SSH"
  vpc_id      = aws_vpc.this.id
  tags        = { Name = "project8-gateway-sg" }
}

resource "aws_security_group" "backend" {
  name        = "project8-backend-sg"
  description = "HTTP from gateway only, admin SSH"
  vpc_id      = aws_vpc.this.id
  tags        = { Name = "project8-backend-sg" }
}

resource "aws_vpc_security_group_ingress_rule" "web" {
  for_each          = toset(["80", "443"])
  security_group_id = aws_security_group.gateway.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = tonumber(each.value)
  to_port           = tonumber(each.value)
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "ssh" {
  for_each = {
    gateway = aws_security_group.gateway.id
    backend = aws_security_group.backend.id
  }
  security_group_id = each.value
  cidr_ipv4         = var.admin_cidr
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "backend_http" {
  security_group_id            = aws_security_group.backend.id
  referenced_security_group_id = aws_security_group.gateway.id
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "all" {
  for_each = {
    gateway = aws_security_group.gateway.id
    backend = aws_security_group.backend.id
  }
  security_group_id = each.value
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

output "gateway_subnet_id" { value = aws_subnet.this["gateway"].id }
output "backend_subnet_id" { value = aws_subnet.this["backend"].id }
output "gateway_sg_id" { value = aws_security_group.gateway.id }
output "backend_sg_id" { value = aws_security_group.backend.id }
