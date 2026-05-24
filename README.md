# Terraform EC2 Infrastructure

Production-grade modular Terraform configuration for provisioning a complete AWS EC2 environment including VPC, security groups, key pairs, and EC2 instances.

## Project Structure

```
terraform-ec2/
├── main.tf                 # Root module orchestration
├── variables.tf            # Input variables
├── outputs.tf              # Output values
├── provider.tf             # AWS provider configuration
├── terraform.tf            # Terraform version constraints
├── terraform.tfvars        # Variable values (customize this)
├── userdata.sh             # EC2 cloud-init bootstrap script
├── modules/                # Reusable modules
│   ├── vpc/                # VPC, subnets, IGW, NAT
│   ├── security_group/     # Security group with ingress/egress
│   ├── instance/           # EC2 instance configuration
│   └── keypair/            # EC2 key pair management
└── README.md               # This file
```

## Quick Start

### 1. Prerequisites

- **Terraform**: `>= 1.10` (see `terraform.tf`)
- **AWS CLI**: Configured with credentials
- **SSH Key Pair**: Generate if needed (`ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa`)

### 2. Clone or Extract This Directory

```bash
cd terraform-ec2
```

### 3. Configure Variables

Edit `terraform.tfvars` to customize:

```hcl
region          = "eu-central-1"        # AWS region
aws_profile     = "genesys"             # AWS CLI profile
environment     = "dev"                 # Environment tag
instance_type   = "t3.micro"            # EC2 instance type
ssh_cidr        = "YOUR-IP/32"          # Your public IP for SSH
key_pair_name   = "terraform-ec2-key"   # Name of SSH key pair
public_key_path = "~/.ssh/id_rsa.pub"   # Path to public key
create_key_pair = false                 # Create new key pair?
enable_nat_gateway = false               # Enable private subnet & NAT?
```

**Important**: Replace `YOUR-IP/32` with your actual public IP.

### 4. Initialize and Plan

```bash
terraform init
terraform validate
terraform plan
```

Review the planned changes carefully before applying.

### 5. Deploy Infrastructure

```bash
terraform apply
```

Confirm with `yes` when prompted.

### 6. Retrieve Outputs

After apply completes:

```bash
terraform output
```

Key outputs:
- `instance_public_ip`: Use to SSH into the instance
- `instance_id`: AWS EC2 instance identifier
- `vpc_id`: VPC resource ID

### 7. Connect to EC2 Instance

```bash
ssh -i ~/.ssh/id_rsa ec2-user@<instance_public_ip>
```

## Architecture

### Default (Public Subnet Only)

```
AWS Account (Region: eu-central-1)
└── VPC (10.0.0.0/16)
    ├── Public Subnet (10.0.1.0/24)
    │   ├── EC2 Instance (t3.micro)
    │   └── Internet Gateway
    └── Route Table: 0.0.0.0/0 → IGW
```

### With NAT Gateway (enable_nat_gateway = true)

```
AWS Account (Region: eu-central-1)
└── VPC (10.0.0.0/16)
    ├── Public Subnet (10.0.1.0/24)
    │   ├── EC2 Instance (t3.micro)
    │   ├── NAT Gateway + Elastic IP
    │   └── Internet Gateway
    └── Private Subnet (10.0.2.0/24)
        └── Route Table: 0.0.0.0/0 → NAT Gateway
```

## Modules

Each module is self-contained and reusable. See module READMEs:

- [VPC Module](modules/vpc/README.md) — VPC, subnets, Internet Gateway, NAT Gateway
- [Security Group Module](modules/security_group/README.md) — Ingress/egress rules
- [EC2 Instance Module](modules/instance/README.md) — Instance, storage, user data
- [Key Pair Module](modules/keypair/README.md) — SSH key pair management

## Variables Reference

### Network Configuration

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `vpc_cidr` | string | `10.0.0.0/16` | VPC CIDR block |
| `public_subnet_cidr` | string | `10.0.1.0/24` | Public subnet CIDR |
| `private_subnet_cidr` | string | `10.0.2.0/24` | Private subnet CIDR (NAT only) |
| `enable_nat_gateway` | bool | `false` | Enable private subnet with NAT |
| `availability_zone` | string | `` | Optional AZ; AWS auto-selects if empty |

### Compute Configuration

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `instance_type` | string | `t3.micro` | EC2 instance type |
| `ami_id` | string | `` | Optional AMI; uses latest Amazon Linux 2 if empty |
| `root_volume_size` | number | `8` | Root volume size in GB |
| `root_volume_type` | string | `gp3` | Root volume type |
| `user_data_file` | string | `userdata.sh` | Bootstrap script path |

### Access Configuration

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `ssh_cidr` | string | `YOUR-IP/32` | CIDR allowed for SSH |
| `key_pair_name` | string | `terraform-ec2-key` | EC2 key pair name |
| `public_key_path` | string | `` | Path to SSH public key |
| `create_key_pair` | bool | `false` | Create new key pair |

### AWS & Tagging

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `region` | string | `eu-central-1` | AWS region |
| `aws_profile` | string | `genesys` | AWS CLI profile |
| `environment` | string | `dev` | Environment tag |
| `project` | string | `terraform-ec2` | Project name |
| `name_prefix` | string | `terraform-ec2` | Resource name prefix |
| `tags` | map(string) | `{}` | Additional tags |

## Common Tasks

### Scale Instance Type

Edit `terraform.tfvars`:

```hcl
instance_type = "t3.small"
```

Then:

```bash
terraform plan
terraform apply
```

### Enable Private Subnet with NAT

Edit `terraform.tfvars`:

```hcl
enable_nat_gateway = true
```

Then:

```bash
terraform plan
terraform apply
```

**Cost Warning**: NAT Gateway incurs charges for data transfer (~$0.045/GB).

### SSH Into Instance

```bash
# Get public IP
terraform output instance_public_ip

# SSH in
ssh -i ~/.ssh/id_rsa ec2-user@<IP>
```

### Customize Bootstrap Script

Edit `userdata.sh`:

```bash
#!/bin/bash
yum update -y
yum install -y your-package
systemctl start your-service
```

The script runs once on EC2 launch.

### Add HTTPS Support

Edit `modules/security_group/main.tf` to add:

```hcl
ingress {
  description = "HTTPS"
  from_port   = 443
  to_port     = 443
  protocol    = "tcp"
  cidr_blocks = ["0.0.0.0/0"]
}
```

Then reapply:

```bash
terraform apply
```

### Destroy Infrastructure

```bash
terraform destroy
```

Confirm with `yes` to delete all resources.

## Outputs

After `terraform apply`, retrieve:

```bash
# All outputs
terraform output

# Specific output
terraform output instance_public_ip
```

Available outputs:

| Output | Description |
|--------|-------------|
| `instance_id` | EC2 instance ID |
| `instance_public_ip` | EC2 public IP address |
| `instance_private_ip` | EC2 private IP address |
| `instance_public_dns` | EC2 public DNS name |
| `security_group_id` | Security group ID |
| `vpc_id` | VPC ID |
| `public_subnet_id` | Public subnet ID |
| `key_pair_name` | Key pair name |

## Cost Estimation

### Default Configuration (t3.micro, no NAT)

- **EC2**: ~$6/month (750 hrs/month free tier included)
- **Data Transfer**: ~$0 (within free tier)
- **Total**: ~$0 (free tier eligible)

### With NAT Gateway

- **NAT Gateway**: ~$32/month (hourly charge)
- **Data Transfer**: ~$0.045/GB (varies by region)
- **EC2**: ~$6/month
- **Total**: ~$40+/month

## Security Best Practices

1. **SSH CIDR**: Always restrict SSH to your IP (`YOUR-IP/32`), not `0.0.0.0/0`
2. **Key Security**: Never commit private SSH keys to version control
3. **VPC**: Use private subnets for sensitive workloads with NAT gateway egress
4. **Security Groups**: Follow least privilege; open only necessary ports
5. **Tags**: Use consistent tags for cost allocation and resource tracking
6. **State**: Keep `terraform.tfstate` secure (use remote backend for teams)

## State Management

By default, Terraform stores state locally in `terraform.tfstate`. For team environments:

### Use Remote Backend (S3 + DynamoDB)

Create `backend.tf`:

```hcl
terraform {
  backend "s3" {
    bucket         = "my-terraform-state"
    key            = "terraform-ec2/terraform.tfstate"
    region         = "eu-central-1"
    encrypt        = true
    dynamodb_table = "terraform-locks"
  }
}
```

Then:

```bash
terraform init
```

### Disable State Locking (Local Only)

Not recommended for teams. Use S3 backend for production.

## Troubleshooting

### "terraform: command not found"

Install Terraform: https://www.terraform.io/downloads

### "Error: invalid or expired AWS credentials"

Check AWS CLI configuration:

```bash
aws sts get-caller-identity
```

Ensure `aws_profile` in `terraform.tfvars` matches a configured profile.

### "Error: resource already exists"

Terraform tried to create a resource that already exists in AWS. Options:

1. Import the resource:
   ```bash
   terraform import aws_instance.this i-1234567890abcdef0
   ```

2. Or destroy and recreate:
   ```bash
   terraform destroy
   terraform apply
   ```

### SSH Connection Timeout

- Verify security group allows SSH (port 22)
- Check instance is in a public subnet with public IP assigned
- Confirm your IP is in the `ssh_cidr` range
- Verify EC2 instance is in running state

## Contributing

To extend this project:

1. Create new modules under `modules/`
2. Update root `main.tf` to call new modules
3. Add variables to root `variables.tf`
4. Document in module README

## License

MIT License — Use freely for personal or commercial projects

## Support

For issues, refer to:

- [Terraform Docs](https://www.terraform.io/docs)
- [AWS Terraform Provider](https://registry.terraform.io/providers/hashicorp/aws/latest)
- [AWS EC2 Documentation](https://docs.aws.amazon.com/ec2/)
# terraform_ec2
