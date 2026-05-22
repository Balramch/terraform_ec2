# Key Pair Module

Reusable Terraform module for provisioning AWS EC2 Key Pairs from existing SSH public keys.

## Features

- **Optional Creation**: Only creates key pair if `create_key_pair = true`
- **Public Key File**: Uses existing SSH public key file
- **Reuse Support**: Reference existing key pairs without creating new ones
- **Tagging**: Standard naming conventions

## Usage

### Create New Key Pair

```hcl
module "keypair" {
  source          = "./modules/keypair"
  key_name        = "my-app-key"
  public_key_path = "~/.ssh/id_rsa.pub"
  create_key_pair = true
}
```

### Reference Existing Key Pair

```hcl
module "keypair" {
  source          = "./modules/keypair"
  key_name        = "existing-key"
  create_key_pair = false
}
```

## Inputs

| Name | Type | Default | Description |
|------|------|---------|-------------|
| `key_name` | string | `"terraform-ec2-key"` | EC2 key pair name |
| `public_key_path` | string | `""` | Path to SSH public key file (`.pub`) |
| `create_key_pair` | bool | `false` | Whether to create key pair from public key |

## Outputs

| Name | Description |
|------|-------------|
| `key_pair_name` | EC2 key pair name |

## SSH Key Generation

### Generate New SSH Key Pair (if needed)

```bash
ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa -N ""
```

### Use Existing Public Key

```bash
cat ~/.ssh/id_rsa.pub
```

## Security Considerations

- **Private Key Security**: Protect your `.pem` or `id_rsa` file carefully; never commit to version control
- **Key Reuse**: Terraform manages only the AWS side; local key files are outside Terraform scope
- **Key Deletion**: Deleting this module does **not** delete the EC2 key pair from AWS (manual cleanup required)
- **Rotation**: Generate new keys periodically and update both locally and in AWS

## Common Workflows

### First-Time Setup (with new key)

```bash
ssh-keygen -t rsa -b 4096 -f ~/.ssh/terraform-key -N ""
# Update terraform.tfvars:
# public_key_path = "~/.ssh/terraform-key.pub"
# create_key_pair = true
terraform apply
```

### Existing Key Reuse

```hcl
# terraform.tfvars
key_name        = "existing-key"
create_key_pair = false
# Use this if the key pair already exists in AWS
```

## SSH Connection Example

```bash
ssh -i ~/.ssh/id_rsa ec2-user@<instance-public-ip>
```

## Notes

- The module uses `create_key_pair = true` only on first apply
- AWS key pairs and local SSH keys are independent resources
- If key pair is manually deleted from AWS, Terraform will recreate it on next apply
