# Development Environment Infrastructure

# VPC Module
module "vpc" {
  source = "../../modules/vpc"

  project_name           = var.project_name
  environment           = var.environment
  vpc_cidr              = var.vpc_cidr
  public_subnet_count   = var.public_subnet_count
  private_subnet_count  = var.private_subnet_count
  enable_nat_gateway    = var.enable_nat_gateway
}

# EKS Module
module "eks" {
  source = "../../modules/eks"

  project_name                           = var.project_name
  environment                           = var.environment
  vpc_id                                = module.vpc.vpc_id
  private_subnet_ids                    = module.vpc.private_subnet_ids
  public_subnet_ids                     = module.vpc.public_subnet_ids
  kubernetes_version                    = var.kubernetes_version
  cluster_endpoint_public_access_cidrs  = var.cluster_endpoint_public_access_cidrs
  cluster_enabled_log_types             = var.cluster_enabled_log_types
  node_group_capacity_type              = var.node_group_capacity_type
  node_group_instance_types             = var.node_group_instance_types
  node_group_ami_type                   = var.node_group_ami_type
  node_group_disk_size                  = var.node_group_disk_size
  node_group_desired_size               = var.node_group_desired_size
  node_group_max_size                   = var.node_group_max_size
  node_group_min_size                   = var.node_group_min_size

  depends_on = [module.vpc]
}

# Load Balancer Module
module "load_balancer" {
  source = "../../modules/load-balancer"

  project_name = var.project_name
  environment  = var.environment
  cluster_name = module.eks.cluster_id
  vpc_id       = module.vpc.vpc_id

  depends_on = [module.eks]
}

# Monitoring Module
module "monitoring" {
  source = "../../modules/monitoring"

  project_name             = var.project_name
  environment             = var.environment
  cluster_name            = module.eks.cluster_id
  aws_region              = var.aws_region
  log_retention_days      = var.log_retention_days
  alert_email             = var.alert_email
  autoscaling_group_name  = module.eks.node_groups_asg_names[0]
  application_namespace   = var.application_namespace
  cpu_threshold           = var.cpu_threshold
  memory_threshold        = var.memory_threshold
  error_threshold         = var.error_threshold
  request_rate_threshold  = var.request_rate_threshold

  depends_on = [module.eks]
}

# ECR Repository for the application
resource "aws_ecr_repository" "app" {
  name                 = "${var.project_name}-${var.environment}-app"
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-app"
    Environment = var.environment
  }
}

# ECR Repository Policy
resource "aws_ecr_repository_policy" "app" {
  repository = aws_ecr_repository.app.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowPull"
        Effect = "Allow"
        Principal = {
          AWS = module.eks.cluster_iam_role_arn
        }
        Action = [
          "ecr:GetDownloadUrlForLayer",
          "ecr:BatchGetImage",
          "ecr:BatchCheckLayerAvailability"
        ]
      }
    ]
  })
}

# OIDC Identity Provider for EKS
data "tls_certificate" "eks" {
  url = module.eks.cluster_endpoint
}

resource "aws_iam_openid_connect_provider" "eks" {
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = [data.tls_certificate.eks.certificates[0].sha1_fingerprint]
  url             = module.eks.cluster_endpoint

  tags = {
    Name        = "${var.project_name}-${var.environment}-eks-oidc"
    Environment = var.environment
  }
}
