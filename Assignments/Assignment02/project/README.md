# Assignment 02: Multi-Tier Web Stack (Terraform + Nginx)

## Architecture
```mermaid
flowchart TD
  C[Client] -->|HTTPS 443| IGW[Internet Gateway] --> N[Nginx proxy]
  N -->|HTTP 80| W1[web-1 primary]
  N -->|HTTP 80| W2[web-2 primary]
  N -->|HTTP 80| W3[web-3 backup]
```

## Prerequisites
Ubuntu server (used as permitted by the instructor), AWS CLI, Terraform 1.9+,
AWS lab account (ap-southeast-1), SSH key.

## Deploy
cp terraform.tfvars.example terraform.tfvars, then: terraform init, validate,
plan -out=assignment02.tfplan, apply assignment02.tfplan. Remove with terraform destroy.

## Networking
The VPC is created in root main.tf. Its id and default_route_table_id are passed to
the networking module, which creates the public subnet and Internet Gateway and adds
0.0.0.0/0 -> IGW to the VPC main route table. The subnet uses that table.

## Modules
| Module | Inputs | Outputs |
|---|---|---|
| networking | vpc_id, default_route_table_id, subnet_cidr_block, availability_zone, env_prefix | vpc_id, subnet_id, igw_id, route_table_id |
| security | vpc_id, env_prefix, my_ip | nginx_sg_id, backend_sg_id |
| webserver | env_prefix, instance_name, instance_type, ami_id, availability_zone, subnet_id, security_group_id, public_key, script_path, instance_suffix, common_tags | instance_id, public_ip, private_ip |

## Security rules
| Group | 22 | 80 | 443 | Egress |
|---|---|---|---|---|
| nginx | my IP/32 | 0.0.0.0/0 | 0.0.0.0/0 | all |
| backend | my IP/32 | nginx SG only | none | all |

## Backend configuration
Upstream uses private IPs on port 80; web-3 is marked backup. See scripts/nginx-final.conf.

## Tests
Load balancing (/backend-check), cache MISS then HIT, failover, TLS and redirect,
custom 404/502, rate limit (429), health check script (scripts/health-check.sh).

## Logs
/var/log/nginx/access.log, /var/log/nginx/error.log,
/var/log/cloud-init-output.log, ~/backend-health.log

## Troubleshooting
502: check private IPs, backend security group and httpd. SSH timeout: server public IP
changed, run terraform apply again.

## Backup test and limitations
The test shows web-3 takes traffic only when both primaries are unavailable.
There is still one Nginx proxy in one Availability Zone, so both are single points of failure.
