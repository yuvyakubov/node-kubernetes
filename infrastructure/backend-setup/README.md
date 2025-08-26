# Terraform Backend Setup

This directory contains the Terraform configuration to set up the remote backend infrastructure (S3 bucket and DynamoDB table) for storing Terraform state.

## Overview

The backend setup creates:
- **S3 Bucket**: Stores Terraform state files with versioning and encryption
- **DynamoDB Table**: Provides state locking to prevent concurrent modifications
- **Security**: Bucket policies to enforce secure transport and block public access

## Prerequisites

1. **AWS CLI** configured with appropriate credentials
2. **Terraform** >= 1.0 installed
3. **AWS Permissions** to create S3 buckets and DynamoDB tables

## Quick Setup

### 1. Configure Variables (Optional)

The backend setup uses `backend.auto.tfvars` which is automatically loaded. You can modify it if needed:

```bash
# Navigate to backend setup directory
cd infrastructure/backend-setup

# Edit the auto-loaded variables file
nano backend.auto.tfvars
```

**Important**: S3 bucket names must be globally unique. Consider adding your organization name or a random suffix.

### 2. Deploy Backend Infrastructure

```bash
# Initialize Terraform
terraform init

# Review the plan
terraform plan

# Deploy the backend infrastructure
terraform apply
```

### 2. Verify Backend Resources

After deployment, verify the resources were created:

```bash
# Check S3 bucket
aws s3 ls | grep node-kube-terraform-state

# Check DynamoDB table
aws dynamodb describe-table --table-name node-kube-terraform-locks
```

### 3. Configure Main Infrastructure

The main infrastructure is already configured to use this backend. The backend configuration in `../providers.tf` should match the resources created here.

## Configuration

### Default Values

- **S3 Bucket**: `node-kube-terraform-state`
- **DynamoDB Table**: `node-kube-terraform-locks`
- **Region**: `us-west-2`

### Customization

To customize the backend configuration, create a `terraform.tfvars` file:

```hcl
# terraform.tfvars
project_name         = "my-project"
environment         = "prod"
aws_region          = "us-east-1"
state_bucket_name   = "my-project-terraform-state"
dynamodb_table_name = "my-project-terraform-locks"
```

## Security Features

### S3 Bucket Security
- **Versioning**: Enabled to track state file changes
- **Encryption**: Server-side encryption with AES256
- **Public Access**: Completely blocked
- **Secure Transport**: HTTPS required for all operations

### DynamoDB Security
- **Billing Mode**: Pay-per-request to minimize costs
- **Encryption**: Default encryption at rest

## Cost Considerations

### S3 Costs
- **Storage**: ~$0.023 per GB per month (Standard tier)
- **Requests**: Minimal cost for Terraform operations
- **Versioning**: Additional storage for previous state versions

### DynamoDB Costs
- **Pay-per-request**: Only charged for actual read/write operations
- **Typical usage**: <$1/month for small teams

**Estimated monthly cost**: $1-5 depending on usage

## Troubleshooting

### Common Issues

1. **Bucket Name Already Exists**
   ```bash
   # S3 bucket names must be globally unique
   # Change the bucket name in variables or terraform.tfvars
   ```

2. **Insufficient Permissions**
   ```bash
   # Ensure your AWS credentials have permissions for:
   # - s3:CreateBucket, s3:PutBucketPolicy, etc.
   # - dynamodb:CreateTable, dynamodb:DescribeTable, etc.
   ```

3. **Region Mismatch**
   ```bash
   # Ensure the region in backend-setup matches the region in main infrastructure
   ```

### Useful Commands

```bash
# Check bucket contents
aws s3 ls s3://node-kube-terraform-state/

# Check DynamoDB table status
aws dynamodb describe-table --table-name node-kube-terraform-locks

# List all state locks (should be empty when not running terraform)
aws dynamodb scan --table-name node-kube-terraform-locks
```

## Cleanup

⚠️ **Warning**: Only destroy the backend after destroying all infrastructure that uses it.

```bash
# First, destroy main infrastructure
cd ../
terraform destroy

# Then destroy backend (this will delete all state history)
cd backend-setup/
terraform destroy
```

## Migration from Local State

If you have existing local state files, you can migrate them:

1. Deploy the backend infrastructure
2. Add the backend configuration to your main Terraform
3. Run `terraform init` and confirm the migration when prompted

## Best Practices

1. **Backup**: The S3 bucket versioning provides automatic backups
2. **Access Control**: Use IAM policies to restrict access to the state bucket
3. **Monitoring**: Consider adding CloudWatch alarms for bucket access
4. **Team Access**: Ensure all team members have access to the backend resources

## Support

For issues with the backend setup:
1. Check AWS CloudTrail for API call errors
2. Verify IAM permissions
3. Ensure bucket names are globally unique
4. Check region consistency across configurations
