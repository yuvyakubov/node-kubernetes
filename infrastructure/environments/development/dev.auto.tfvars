# Development Environment Configuration
region      = "us-west-2"
environment = "development"
project_name = "node-kube"

# VPC Configuration
vpc_cidr                = "10.0.0.0/16"
availability_zones      = ["us-west-2a", "us-west-2b"]
public_subnet_cidrs     = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidrs    = ["10.0.10.0/24", "10.0.20.0/24"]
enable_nat_gateway      = false  # Cost optimization - no NAT gateway
enable_vpn_gateway      = false
enable_dns_hostnames    = true
enable_dns_support      = true

# EKS Configuration
cluster_version = "1.28"

# Node Group Configuration (minimal for development)
node_group_instance_types  = ["t3.small"]
node_group_capacity_type   = "SPOT"  # Cost optimization
node_group_desired_size    = 2
node_group_max_size        = 3
node_group_min_size        = 1

# Monitoring Configuration
alert_email         = ""  # Add your email for alerts
slack_webhook_url   = ""  # Add your Slack webhook URL for alerts

# Tags
tags = {
  Terraform   = "true"
  Environment = "development"
  Project     = "node-kube"
  Owner       = "DevOps Team"
  CostCenter  = "Development"
}
