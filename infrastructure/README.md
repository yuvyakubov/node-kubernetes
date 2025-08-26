# Node-Kube Infrastructure

This repository contains modularized Terraform infrastructure for deploying a Node.js application on AWS EKS with separate development and production environments.

## Architecture Overview

The infrastructure consists of the following components:

- **VPC Module**: Creates a Virtual Private Cloud with public and private subnets
- **EKS Module**: Sets up an Amazon EKS cluster with managed node groups
- **Load Balancer Module**: Configures AWS Load Balancer Controller for ingress
- **Monitoring Module**: Implements CloudWatch monitoring, logging, and alerting

## Directory Structure

```
infrastructure/
├── backend-setup/              # S3 backend and DynamoDB setup
│   ├── main.tf
│   ├── provider.tf
│   ├── outputs.tf
│   ├── backend.auto.tfvars
│   └── README.md
├── modules/                    # Reusable Terraform modules
│   ├── vpc/                   # VPC module
│   ├── eks/                   # EKS cluster module
│   ├── load-balancer/         # Load balancer module
│   └── monitoring/            # Monitoring and logging module
├── environments/              # Environment-specific configurations
│   ├── development/           # Development environment
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   ├── providers.tf
│   │   └── dev.auto.tfvars
│   └── production/            # Production environment
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│       ├── providers.tf
│       └── prod.auto.tfvars
└── README.md
```

## Prerequisites

1. **AWS CLI**: Install and configure AWS CLI with appropriate credentials
   ```bash
   aws configure
   ```

2. **Terraform**: Install Terraform >= 1.0
   ```bash
   # macOS
   brew install terraform
   
   # Or download from https://terraform.io/downloads
   ```

3. **kubectl**: Install kubectl for Kubernetes management
   ```bash
   # macOS
   brew install kubectl
   ```

4. **AWS IAM Permissions**: Ensure your AWS user/role has permissions for:
   - VPC management
   - EKS cluster management
   - IAM role creation
   - CloudWatch access
   - ECR access
   - S3 and DynamoDB access

## Deployment Instructions

### Step 1: Set Up Remote Backend

First, create the S3 bucket and DynamoDB table for Terraform state management:

```bash
cd infrastructure/backend-setup
terraform init
terraform plan
terraform apply
```

### Step 2: Deploy Development Environment

```bash
cd ../environments/development

# Initialize Terraform
terraform init

# Review the plan
terraform plan

# Apply the infrastructure
terraform apply
```

### Step 3: Deploy Production Environment

```bash
cd ../production

# Initialize Terraform
terraform init

# Review the plan
terraform plan

# Apply the infrastructure
terraform apply
```

### Step 4: Configure kubectl

After deployment, configure kubectl to connect to your EKS cluster:

```bash
# For development
aws eks update-kubeconfig --region us-west-2 --name node-kube-development-cluster

# For production
aws eks update-kubeconfig --region us-west-2 --name node-kube-production-cluster
```

## Environment Configuration

### Development Environment

- **VPC CIDR**: 10.0.0.0/16
- **Instance Types**: t3.small (SPOT instances)
- **Node Count**: 2 desired, 1-3 range
- **Cost Optimized**: No NAT Gateway, SPOT instances

### Production Environment

- **VPC CIDR**: 10.1.0.0/16
- **Instance Types**: t3.medium (SPOT instances)
- **Node Count**: 3 desired, 2-6 range
- **Higher Availability**: 3 AZs, more nodes

## Key Features

### Cost Optimization

- **SPOT Instances**: Both environments use SPOT instances for significant cost savings
- **No NAT Gateway**: Private subnets without NAT gateway to reduce costs
- **Minimal Instance Types**: t3.small for dev, t3.medium for prod

### Security

- **Private Subnets**: EKS nodes run in private subnets
- **Security Groups**: Properly configured security groups for cluster communication
- **IAM Roles**: Least privilege IAM roles for EKS and node groups

### Monitoring

- **CloudWatch Logs**: Centralized logging for EKS cluster
- **CloudWatch Metrics**: CPU, memory, and custom application metrics
- **CloudWatch Alarms**: Automated alerting for critical metrics
- **CloudWatch Dashboard**: Visual monitoring dashboard

### High Availability

- **Multi-AZ Deployment**: Resources spread across multiple availability zones
- **Auto Scaling**: EKS managed node groups with auto-scaling
- **Load Balancing**: AWS Load Balancer Controller for traffic distribution

## Customization

### Modifying Variables

Edit the `.auto.tfvars` files in each environment to customize:

- Instance types and sizes
- Node group scaling parameters
- VPC CIDR blocks
- Alert email addresses
- Slack webhook URLs

### Adding Monitoring

To enable email alerts, update the `alert_email` variable in your `.auto.tfvars` files:

```hcl
alert_email = "your-email@example.com"
```

To enable Slack alerts, update the `slack_webhook_url` variable:

```hcl
slack_webhook_url = "https://hooks.slack.com/services/YOUR/SLACK/WEBHOOK"
```

## Application Deployment

After the infrastructure is deployed, you can deploy your Node.js application:

1. **Build and Push Docker Image**:
   ```bash
   # Build the image
   docker build -t node-kube-app:latest .
   
   # Tag for ECR
   docker tag node-kube-app:latest <account-id>.dkr.ecr.us-west-2.amazonaws.com/node-kube-app:latest
   
   # Push to ECR
   docker push <account-id>.dkr.ecr.us-west-2.amazonaws.com/node-kube-app:latest
   ```

2. **Deploy to Kubernetes**:
   ```bash
   kubectl apply -f node_service/k8s/
   ```

## Cleanup

To destroy the infrastructure:

```bash
# Destroy development environment
cd infrastructure/environments/development
terraform destroy

# Destroy production environment
cd ../production
terraform destroy

# Destroy backend (optional)
cd ../../backend-setup
terraform destroy
```

## Troubleshooting

### Common Issues

1. **AWS Credentials**: Ensure AWS credentials are properly configured
2. **Terraform State**: If state becomes corrupted, check S3 bucket and DynamoDB table
3. **EKS Access**: Use `aws eks update-kubeconfig` to configure kubectl access
4. **Node Group Issues**: Check CloudWatch logs for node group scaling issues

### Useful Commands

```bash
# Check EKS cluster status
aws eks describe-cluster --name node-kube-development-cluster

# List EKS node groups
aws eks list-nodegroups --cluster-name node-kube-development-cluster

# Check kubectl connectivity
kubectl get nodes

# View CloudWatch logs
aws logs describe-log-groups --log-group-name-prefix "/aws/eks/node-kube"
```

## Support

For issues or questions:

1. Check the Terraform documentation
2. Review AWS EKS documentation
3. Check CloudWatch logs for detailed error messages
4. Ensure all prerequisites are properly installed and configured

## Cost Estimation

Estimated monthly costs (us-west-2):

### Development Environment
- EKS Cluster: ~$73/month
- 2x t3.small SPOT instances: ~$15/month
- Load Balancer: ~$18/month
- **Total: ~$106/month**

### Production Environment
- EKS Cluster: ~$73/month
- 3x t3.medium SPOT instances: ~$45/month
- Load Balancer: ~$18/month
- **Total: ~$136/month**

*Note: Costs may vary based on actual usage, data transfer, and AWS pricing changes.*
