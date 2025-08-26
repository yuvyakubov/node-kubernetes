# VPC Module
module "vpc" {
  source = "../../modules/vpc"

  project_name             = var.project_name
  environment              = var.environment
  vpc_cidr                 = var.vpc_cidr
  availability_zones       = var.availability_zones
  public_subnet_cidrs      = var.public_subnet_cidrs
  private_subnet_cidrs     = var.private_subnet_cidrs
  enable_nat_gateway       = var.enable_nat_gateway
  enable_vpn_gateway       = var.enable_vpn_gateway
  enable_dns_hostnames     = var.enable_dns_hostnames
  enable_dns_support       = var.enable_dns_support
  tags                     = var.tags
}

# EKS Module
module "eks" {
  source = "../../modules/eks"

  project_name                = var.project_name
  environment                 = var.environment
  cluster_version             = var.cluster_version
  vpc_id                      = module.vpc.vpc_id
  private_subnet_ids          = module.vpc.private_subnets
  node_group_instance_types   = var.node_group_instance_types
  node_group_capacity_type    = var.node_group_capacity_type
  node_group_desired_size     = var.node_group_desired_size
  node_group_max_size         = var.node_group_max_size
  node_group_min_size         = var.node_group_min_size
  tags                        = var.tags

  depends_on = [module.vpc]
}

# Load Balancer Module
module "load_balancer" {
  source = "../../modules/load-balancer"

  project_name       = var.project_name
  environment        = var.environment
  cluster_name       = module.eks.cluster_id
  cluster_oidc_issuer_url = module.eks.cluster_oidc_issuer_url
  tags               = var.tags

  depends_on = [module.eks]
}

# Monitoring Module
module "monitoring" {
  source = "../../modules/monitoring"

  project_name       = var.project_name
  environment        = var.environment
  cluster_name       = module.eks.cluster_id
  alert_email        = var.alert_email
  slack_webhook_url  = var.slack_webhook_url
  tags               = var.tags

  depends_on = [module.eks]
}
