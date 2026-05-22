# Security Group Module

Reusable Terraform module for provisioning an AWS Security Group with configurable ingress and egress rules optimized for EC2 instances.

## Features

- **SSH Access**: Restricted by CIDR block (default: `YOUR-IP/32`)
- **HTTP Access**: Open to the world (`0.0.0.0/0`)
- **Egress**: All protocols allowed outbound to anywhere
- **VPC-Scoped**: Creates security group in specified VPC
- **Tagging**: Automatic naming and user-defined tags

## Usage

```hcl
module "security_group" {
  source      = "./modules/security_group"
  name_prefix = "my-app"
  vpc_id      = module.vpc.vpc_id
  ssh_cidr    = "203.0.113.0/32"
  tags        = { Environment = "dev" }
}
```

## Inputs

| Name | Type | Default | Description |
|------|------|---------|-------------|
| `name_prefix` | string | `"terraform-ec2"` | Prefix for security group name |
| `vpc_id` | string | Required | VPC ID where security group is created |
| `ssh_cidr` | string | `"YOUR-IP/32"` | CIDR block allowed for SSH (port 22) |
| `tags` | map(string) | `{}` | Tags applied to the security group |

## Outputs

| Name | Description |
|------|-------------|
| `security_group_id` | Security group resource ID |

## Rules

### Ingress

| Protocol | Port | Source | Description |
|----------|------|--------|-------------|
| TCP | 22 | SSH CIDR | SSH access (restricted) |
| TCP | 80 | 0.0.0.0/0 | HTTP access (public) |

### Egress

| Protocol | Port | Destination | Description |
|----------|------|-------------|-------------|
| All | All | 0.0.0.0/0 | All outbound traffic allowed |

## Example: Allow HTTPS

To add HTTPS (port 443), modify this module's `main.tf` ingress block:

```hcl
ingress {
  description = "HTTPS"
  from_port   = 443
  to_port     = 443
  protocol    = "tcp"
  cidr_blocks = ["0.0.0.0/0"]
}
```

## Security Considerations

- SSH is restricted by default; update `ssh_cidr` with your actual IP
- HTTP is open to the world; restrict if not intended
- Consider adding additional rules for database, cache, or API access as needed
