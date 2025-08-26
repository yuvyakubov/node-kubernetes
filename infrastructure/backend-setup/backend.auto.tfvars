# Backend Setup Variables
# This file is automatically loaded by Terraform

# Project Configuration
project_name = "node-kube"
environment  = "dev"
aws_region   = "us-west-2"

# Backend Resource Names
# Note: S3 bucket names must be globally unique
# Consider adding a random suffix or your organization name
state_bucket_name   = "node-kube-terraform-state"
dynamodb_table_name = "node-kube-terraform-locks"

# Alternative naming examples:
# state_bucket_name   = "mycompany-node-kube-terraform-state"
# state_bucket_name   = "node-kube-terraform-state-12345"
# dynamodb_table_name = "mycompany-node-kube-terraform-locks"
