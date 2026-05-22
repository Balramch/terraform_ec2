# VPC Module

Reusable Terraform module for provisioning an AWS VPC with public subnet, Internet Gateway, and optional private subnet with NAT Gateway.

## Features

- **VPC**: Configurable CIDR block with DNS support enabled
- **Public Subnet**: Auto-assign public IPs with Internet Gateway access
- **Internet Gateway**: Routes `0.0.0.0/0` traffic to the internet
- **Private Subnet** (optional): Provides secure egress via NAT Gateway
- **NAT Gateway**: Allows private subnet resources to reach the internet
- **Elastic IP**: For NAT Gateway public address

## Usage

```hcl
module "vpc" {
  source             = "./modules/vpc"
  name_prefix        = "my-app"
  vpc_cidr           = "10.0.0.0/16"
  public_subnet_cidr = "10.0.1.0/24"
  enable_nat_gateway = false
  tags               = { Environment = "dev" }
}
```

## Inputs

| Name | Type | Default | Description |
|------|------|---------|-------------|
| `name_prefix` | string | `"terraform-ec2"` | Prefix for resource names |
| `vpc_cidr` | string | `"10.0.0.0/16"` | VPC CIDR block |
| `public_subnet_cidr` | string | `"10.0.1.0/24"` | Public subnet CIDR block |
| `availability_zone` | string | `""` | Optional AZ for subnets; AWS selects if empty |
| `enable_nat_gateway` | bool | `false` | Enable NAT Gateway for private subnet internet access |
| `private_subnet_cidr` | string | `"10.0.2.0/24"` | Private subnet CIDR block (only used if NAT enabled) |
| `tags` | map(string) | `{}` | Tags applied to all resources |

## Outputs

| Name | Description |
|------|-------------|
| `vpc_id` | VPC resource ID |
| `public_subnet_id` | Public subnet resource ID |
| `public_subnet_cidr` | Public subnet CIDR block |
| `private_subnet_id` | Private subnet resource ID (null if NAT disabled) |
| `private_subnet_cidr` | Private subnet CIDR block (null if NAT disabled) |
| `nat_gateway_id` | NAT Gateway resource ID (null if NAT disabled) |
| `nat_gateway_ip` | Elastic IP address of NAT Gateway (null if NAT disabled) |

## Architecture

### Public Subnet (Always Created)
```
VPC (10.0.0.0/16)
└── Public Subnet (10.0.1.0/24)
    └── Internet Gateway
        └── Route Table: 0.0.0.0/0 → IGW
```

### Private Subnet (Optional)
```
VPC (10.0.0.0/16)
└── Private Subnet (10.0.2.0/24)
    └── Route Table: 0.0.0.0/0 → NAT Gateway
        └── NAT Gateway (in Public Subnet)
            └── Elastic IP
```

## Notes

- Private subnet creation requires `enable_nat_gateway = true`
- NAT Gateway incurs additional costs for data transfer
- Both subnets share the same availability zone (optionally specified)
- DNS support is enabled by default on the VPC
