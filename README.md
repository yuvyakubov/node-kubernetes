# Node.js Kubernetes Infrastructure

A complete DevOps solution featuring a containerized Node.js application deployed on AWS EKS with Terraform infrastructure, CI/CD pipeline, and monitoring.

## Architecture Overview

This project implements a scalable, cloud-native architecture with the following components:

### Infrastructure Components
- **VPC**: Custom Virtual Private Cloud with public/private subnets across multiple AZs
- **EKS Cluster**: Managed Kubernetes service with auto-scaling node groups
- **Application Load Balancer**: AWS ALB with health checks and SSL termination
- **Auto-scaling**: Horizontal Pod Autoscaler (HPA) and Cluster Autoscaler
- **Monitoring**: CloudWatch metrics, logs, and custom dashboards
- **Alerting**: SNS notifications for critical metrics

### Application Stack
- **Node.js Application**: Simple REST API with health endpoints
- **Docker**: Multi-stage containerization for optimized images
- **Helm Charts**: Kubernetes deployment with environment-specific configurations
- **CI/CD**: GitHub Actions for automated build, test, and deployment

## System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                        AWS Cloud                            │
│  ┌─────────────────────────────────────────────────────────┐ │
│  │                      VPC                                │ │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │ │
│  │  │ Public AZ-1a │  │ Public AZ-1b │  │ Public AZ-1c │  │ │
│  │  │              │  │              │  │              │  │ │
│  │  │     ALB      │  │     ALB      │  │     ALB      │  │ │
│  │  └──────────────┘  └──────────────┘  └──────────────┘  │ │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │ │
│  │  │Private AZ-1a │  │Private AZ-1b │  │Private AZ-1c │  │ │
│  │  │              │  │              │  │              │  │ │
│  │  │ EKS Nodes    │  │ EKS Nodes    │  │ EKS Nodes    │  │ │
│  │  │ (t3.small)   │  │ (t3.small)   │  │ (t3.small)   │  │ │
│  │  └──────────────┘  └──────────────┘  └──────────────┘  │ │
│  └─────────────────────────────────────────────────────────┘ │
│                                                              │
│  ┌─────────────────┐  ┌─────────────────┐                   │
│  │   CloudWatch    │  │      ECR        │                   │
│  │   Monitoring    │  │  Container      │                   │
│  │   & Alerting    │  │   Registry      │                   │
│  └─────────────────┘  └─────────────────┘                   │
└─────────────────────────────────────────────────────────────┘

External:
┌─────────────────┐    ┌─────────────────┐
│   GitHub        │    │   Terraform     │
│   Actions       │    │   State (S3)    │
│   CI/CD         │    │   Lock (DynamoDB│
└─────────────────┘    └─────────────────┘
```

## Key Design Decisions & Tradeoffs

### Infrastructure Decisions
1. **EKS over EC2**: Managed Kubernetes reduces operational overhead
2. **Multi-AZ Deployment**: High availability across 3 availability zones
3. **SPOT Instances**: Cost optimization using spot instances for worker nodes
4. **No NAT Gateway**: Cost optimization - public subnets only for development
5. **Modular Terraform**: Separate modules for VPC, EKS, Load Balancer, and Monitoring

### Application Decisions
1. **Helm over Raw Manifests**: Better templating and environment management
2. **Multi-stage Docker**: Optimized image size and security
3. **Health Checks**: Comprehensive liveness and readiness probes
4. **Environment Separation**: Dedicated dev/prod configurations

### Cost Optimization
- t3.small instances (cheapest viable option)
- SPOT instances for worker nodes
- Minimal replica counts in development
- No NAT gateway (development setup)

## Deployment Instructions

### Prerequisites
- AWS CLI configured with appropriate permissions
- Terraform >= 1.5.0
- kubectl >= 1.28.0
- Helm >= 3.12.0
- Docker
- GitHub account with repository access

### Step 1: Clone Repository
```bash
git clone <repository-url>
cd node-kube
```

### Step 2: Configure AWS Credentials
```bash
aws configure
# Enter your AWS Access Key ID, Secret Access Key, and region (us-west-2)
```

### Step 3: Set Up Terraform Backend (One-time setup)
```bash
cd infrastructure/backend-setup
terraform init
terraform plan
terraform apply
cd ../..
```

### Step 4: Deploy Development Infrastructure
```bash
cd infrastructure/environments/development
terraform init
terraform plan
terraform apply
cd ../../..
```

### Step 5: Configure kubectl
```bash
aws eks update-kubeconfig --region us-west-2 --name node-kube-development-cluster
```

### Step 6: Build and Deploy Application
```bash
# Build Docker image
cd node_service
docker build -t node-kube-app:latest .

# Tag for ECR (replace with your ECR URI)
docker tag node-kube-app:latest <account-id>.dkr.ecr.us-west-2.amazonaws.com/node-kube-app:latest

# Push to ECR
aws ecr get-login-password --region us-west-2 | docker login --username AWS --password-stdin <account-id>.dkr.ecr.us-west-2.amazonaws.com
docker push <account-id>.dkr.ecr.us-west-2.amazonaws.com/node-kube-app:latest

# Deploy with Helm
helm install node-kube-app ./helm/node-kube-app \
  --values ./helm/node-kube-app/values-dev.yaml \
  --set image.repository=<account-id>.dkr.ecr.us-west-2.amazonaws.com/node-kube-app \
  --set image.tag=latest
```

### Step 7: Verify Deployment
```bash
# Check pods
kubectl get pods

# Check services
kubectl get services

# Port forward to test locally
kubectl port-forward service/node-kube-app 8080:80

# Test endpoints
curl http://localhost:8080/health
curl http://localhost:8080/api/hello
```

## CI/CD Pipeline

The GitHub Actions pipeline automatically:

1. **Test**: Runs unit tests and linting
2. **Build**: Creates Docker images
3. **Push**: Uploads to Amazon ECR
4. **Deploy**: Uses Helm to deploy to EKS

### Pipeline Triggers
- `develop` branch → Development environment
- `main` branch → Production environment

### Required GitHub Secrets
```
AWS_ACCESS_KEY_ID
AWS_SECRET_ACCESS_KEY
```

### Manual Infrastructure Deployment
Add `[deploy-infra]` to commit message to trigger infrastructure deployment.

## Monitoring & Alerting

### CloudWatch Dashboards
Access monitoring dashboards at:
```
AWS Console → CloudWatch → Dashboards → "node-kube-{environment}-dashboard"
```

**Available Metrics:**
- CPU Utilization
- Memory Usage
- Request Count
- Response Time
- Error Rate
- Pod Count

### Alerting
Alerts are configured for:
- High CPU usage (>80%)
- High memory usage (>80%)
- Pod failures
- Application errors

**Alert Destinations:**
- Email notifications via SNS
- CloudWatch Alarms

### Logs
Application logs are available in:
```
AWS Console → CloudWatch → Log Groups → "/aws/eks/node-kube-{environment}/application"
```

### Accessing Metrics
```bash
# View HPA status
kubectl get hpa

# View pod metrics
kubectl top pods

# View node metrics
kubectl top nodes

# View application logs
kubectl logs -l app.kubernetes.io/name=node-kube-app
```

## Application Endpoints

Once deployed, the application exposes:

- `GET /health` - Health check endpoint
- `GET /ready` - Readiness check endpoint
- `GET /api/hello` - Hello world endpoint
- `GET /api/counter` - Counter endpoint with metrics

## Environment Management

### Development Environment
- Single replica
- Lower resource limits
- Debug logging
- Relaxed health checks

### Production Environment
- Multiple replicas (3+)
- Higher resource limits
- Info-level logging
- Strict health checks
- Security contexts
- Pod anti-affinity

## Cleanup

To destroy all resources:

```bash
# Uninstall application
helm uninstall node-kube-app

# Destroy development infrastructure
cd infrastructure/environments/development
terraform destroy

# Destroy backend (optional)
cd ../../backend-setup
terraform destroy
```

## Troubleshooting

### Common Issues

1. **EKS Access Denied**
   ```bash
   aws eks update-kubeconfig --region us-west-2 --name node-kube-development-cluster
   ```

2. **Image Pull Errors**
   ```bash
   aws ecr get-login-password --region us-west-2 | docker login --username AWS --password-stdin <account-id>.dkr.ecr.us-west-2.amazonaws.com
   ```

3. **Pod Not Starting**
   ```bash
   kubectl describe pod <pod-name>
   kubectl logs <pod-name>
   ```

### Support
For issues, check:
- CloudWatch logs for application errors
- Kubernetes events: `kubectl get events`
- Terraform state: `terraform show`

## Repository Structure

```
├── README.md                          # This file
├── .gitignore                         # Git ignore patterns
├── infrastructure/                    # Terraform infrastructure
│   ├── modules/                       # Reusable Terraform modules
│   │   ├── vpc/                       # VPC module
│   │   ├── eks/                       # EKS module
│   │   ├── load-balancer/             # ALB module
│   │   └── monitoring/                # CloudWatch module
│   ├── environments/                  # Environment-specific configs
│   │   ├── development/               # Dev environment
│   │   └── production/                # Prod environment
│   └── backend-setup/                 # Terraform state backend
├── node_service/                      # Node.js application
│   ├── src/                           # Application source code
│   ├── helm/                          # Helm charts
│   ├── Dockerfile                     # Container definition
│   └── package.json                   # Node.js dependencies
└── .github/workflows/                 # CI/CD pipelines
    ├── deploy.yml                     # Application deployment
    └── infrastructure.yml             # Infrastructure deployment
