# Terraform Remote Backend Migration Guide

## Overview
This guide walks you through migrating your Terraform state from local state files to AWS S3 with DynamoDB state locking.

## Prerequisites
- AWS account with appropriate IAM permissions
- AWS CLI configured with credentials
- Terraform installed locally

## Step-by-Step Migration

### Step 1: Create the Backend Infrastructure
The S3 bucket and DynamoDB table must be created BEFORE you initialize the main Terraform configuration.

**Option A: Using the provided backend-setup.tf**
```bash
# Create a temporary directory for backend setup
mkdir terraform-backend
cd terraform-backend

# Copy backend-setup.tf from the main directory
cp ../backend-setup.tf ./main.tf

# Initialize and apply
terraform init
terraform apply

# Return to main directory
cd ..
```

**Option B: Using AWS CLI (Manual)**
```bash
# Create S3 bucket
aws s3 mb s3://terraform-s3-bucket --region eu-central-1

# Enable versioning
aws s3api put-bucket-versioning \
  --bucket terraform-s3-bucket \
  --versioning-configuration Status=Enabled

# Create DynamoDB table
aws dynamodb create-table \
  --table-name terraform-dynamo \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region us-east-1
```

### Step 2: Initialize with Remote Backend
Once the S3 bucket and DynamoDB table exist:

```bash
# From the main terraform directory
cd /Users/balram/Devsecops/terraform/terraform_ec2

# Initialize Terraform (this will prompt to migrate state)
terraform init

# When prompted, select "yes" to copy existing state to the new backend
```

### Step 3: Verify Migration
```bash
# Check that state was migrated
terraform state list

# The local state files can now be safely deleted:
rm -f terraform.tfstate*
rm -f terraform.tfstate.backup*
rm -f terraform.tfstate.restore
```

## Configuration Details

**Backend Configuration (backend.tf):**
- **Bucket**: terraform-s3-bucket
- **Key**: terraform/terraform.tfstate
- **Region**: us-east-1
- **Encryption**: Enabled (AES256)
- **DynamoDB Table**: terraform-dynamo

## Security Best Practices

✅ **Implemented:**
- ✓ State encryption at rest (AES256)
- ✓ S3 bucket versioning enabled
- ✓ DynamoDB for state locking (prevents concurrent modifications)
- ✓ Public access blocked

📋 **Additional Recommendations:**
- Enable MFA Delete on the S3 bucket for extra protection
- Implement IAM policies to restrict who can access the bucket
- Use S3 Object Lock for compliance requirements
- Enable CloudTrail logging for audit trails
- Consider using Terraform Cloud/Enterprise for enhanced security and collaboration

## Customization

To modify the backend configuration:

1. **Change S3 bucket name**: Edit `backend.tf` and update the bucket name
2. **Change DynamoDB table name**: Edit `backend.tf` and update the dynamodb_table value
3. **Change region**: Update `backend.tf` (ensure S3 bucket exists in that region)
4. **Change encryption**: Modify `aws_s3_bucket_server_side_encryption_configuration` in `backend-setup.tf`

## Troubleshooting

**Issue**: "NoSuchBucket" error during terraform init
- **Solution**: Ensure the S3 bucket exists and you have permissions to access it

**Issue**: "Resource already exists" when applying backend-setup.tf
- **Solution**: The resources already exist; you can safely run terraform destroy or skip this step

**Issue**: State file conflicts during migration
- **Solution**: Terraform will backup your current state automatically. Check for `.backup` files

## Rollback to Local State

If needed, you can rollback to local state:
```bash
# Edit backend.tf and remove the backend block (or comment it out)
terraform init  # Select "yes" to copy state back locally
```

## Next Steps

After successful migration:
1. Update your CI/CD pipelines to authenticate with AWS
2. Share the backend.tf configuration with your team
3. Document AWS credentials management in your team processes
4. Consider setting up Terraform Cloud/Enterprise for team collaboration
