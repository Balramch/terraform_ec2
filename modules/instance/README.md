# EC2 Instance Module

Reusable Terraform module for provisioning AWS EC2 instances with configurable AMI, instance type, storage, and user data.

## Features

- **Auto AMI Selection**: Uses latest Amazon Linux 2 AMI if not specified
- **User Data**: Supports cloud-init scripts for bootstrap
- **Custom Storage**: Configurable root volume size and type (gp3 default)
- **Key-Pair SSH**: Secure SSH access via EC2 key pair
- **Public IP**: Auto-assigned for instances in public subnets
- **Tagging**: Automatic naming and user-defined tags

## Usage

```hcl
module "ec2" {
  source            = "./modules/instance"
  name_prefix       = "my-app"
  instance_type     = "t3.micro"
  subnet_id         = module.vpc.public_subnet_id
  security_group_id = module.security_group.security_group_id
  key_name          = "my-key"
  user_data_file    = "userdata.sh"
  tags              = { Environment = "dev" }
}
```

## Inputs

| Name | Type | Default | Description |
|------|------|---------|-------------|
| `name_prefix` | string | `"terraform-ec2"` | Instance name prefix |
| `instance_type` | string | `"t3.micro"` | EC2 instance type |
| `ami_id` | string | `""` | Optional AMI ID; uses latest Amazon Linux 2 if empty |
| `subnet_id` | string | Required | Subnet ID for instance placement |
| `security_group_id` | string | Required | Security group ID for network access |
| `key_name` | string | Required | EC2 key pair name for SSH |
| `user_data_file` | string | `"userdata.sh"` | Path to cloud-init script |
| `root_volume_size` | number | `8` | Root volume size in GB |
| `root_volume_type` | string | `"gp3"` | Root volume type (gp2, gp3, io1, etc.) |
| `tags` | map(string) | `{}` | Tags applied to the instance |

## Outputs

| Name | Description |
|------|-------------|
| `instance_id` | EC2 instance resource ID |
| `public_ip` | Public IP address (if in public subnet) |
| `private_ip` | Private IP address |
| `public_dns` | Public DNS name (if in public subnet) |

## User Data

Provide a shell script file path via `user_data_file`:

```bash
#!/bin/bash
yum update -y
yum install -y nginx
systemctl enable nginx
systemctl start nginx
```

The module reads this file and passes it as cloud-init user data.

## Storage Configuration

### Default (gp3)
- 8 GB volume
- Good for general-purpose workloads
- Balance of cost and performance

### For Higher Performance (io1)
```hcl
root_volume_type = "io1"
root_volume_size = 16
```

### For Cost Optimization (gp2)
```hcl
root_volume_type = "gp2"
root_volume_size = 10
```

## Instance Types

| Type | vCPU | Memory | Best For |
|------|------|--------|----------|
| t3.micro | 1 | 1 GB | Testing, small apps |
| t3.small | 2 | 2 GB | Light workloads |
| t3.medium | 2 | 4 GB | Small services |
| t3.large | 2 | 8 GB | Medium services |

## Notes

- Public IP is automatically assigned if instance is in a public subnet
- User data script must be executable and start with `#!/bin/bash`
- Changing AMI or instance type requires instance replacement
- Volume changes may require stopping the instance
