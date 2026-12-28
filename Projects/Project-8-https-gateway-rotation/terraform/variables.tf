variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "admin_cidr" {
  type        = string
  description = "Your public IP with /32"
  validation {
    condition     = can(cidrhost(var.admin_cidr, 0)) && var.admin_cidr != "0.0.0.0/0"
    error_message = "admin_cidr must be a valid CIDR and not 0.0.0.0/0."
  }
}

variable "public_key_path" {
  type = string
}

variable "gateway_instance_type" {
  type    = string
  default = "t3.micro"
}

variable "backends" {
  type = map(object({ instance_type = string }))
  default = {
    static = { instance_type = "t3.micro" }
    apache = { instance_type = "t3.micro" }
    php    = { instance_type = "t3.micro" }
  }
  validation {
    condition = length(var.backends) == 3 && alltrue([
      for k in keys(var.backends) : contains(["static", "apache", "php"], k)
    ])
    error_message = "Backends must be exactly: static, apache, php."
  }
}

variable "cert_validity_days" {
  type    = number
  default = 365
  validation {
    condition     = var.cert_validity_days > 30 && var.cert_validity_days <= 825 && floor(var.cert_validity_days) == var.cert_validity_days
    error_message = "cert_validity_days must be a whole number from 31 to 825."
  }
}
