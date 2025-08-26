# Production Environment Configuration
region      = "us-west-2"
environment = "production"
project_name = "node-kube"

# VPC Configuration (Different CIDR from dev to avoid conflicts)
vpc_cidr                = "10.1.0.0/16"
availability_zones      = ["us-west-2a", "us-west-2b", "us-west-2c"]
public_subnet_cidrs     = ["10.1.1.0/24", "10.1.2.0/24", "10.1.3.0/24"]
private_subnet_cidrs    = ["10.1.10.0/24", "10.1.20.0/24", "10.1.30.0/24"]
enable_nat_gateway      = false  # Cost optimization - no NAT gateway
enable_vpn_gateway      = false
enable_dns_hostnames    = true
enable_dns_support      = true

# EKS Configuration
cluster_version = "1.28"

# Node Group Configuration (Higher capacity for production)
node_group_instance_types  = ["t3.medium"]  # Slightly larger instances for production
node_group_capacity_type   = "SPOT"         # Still using SPOT for cost optimization
node_group_desired_size    = 3              # More nodes for production
node_group_max_size        = 6              # Higher max for scaling
node_group_min_size        = 2              # Higher minimum for availability

# Monitoring Configuration
alert_email         = ""  # Add your email for production alerts
slack_webhook_url   = ""  # Add your Slack webhook URL for production alerts

# Tags
tags = {
  Terraform   = "true"
  Environment = "production"
  Project     = "node-kube"
  Owner       = "DevOps Team"
  CostCenter  = "Production"
  Backup      = "required"
  Monitoring  = "critical"
}
