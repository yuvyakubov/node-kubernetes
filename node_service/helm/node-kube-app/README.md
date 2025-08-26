# Node Kube App Helm Chart

This Helm chart deploys a Node.js application to Kubernetes with support for multiple environments (development and production).

## Prerequisites

- Kubernetes cluster (EKS, GKE, AKS, or local cluster)
- Helm 3.x installed
- kubectl configured to access your cluster

## Chart Structure

```
helm/node-kube-app/
├── Chart.yaml                 # Chart metadata
├── values.yaml                # Default values
├── values-dev.yaml            # Development environment values
├── values-prod.yaml           # Production environment values
├── templates/
│   ├── _helpers.tpl           # Template helpers
│   ├── deployment.yaml        # Kubernetes Deployment
│   ├── service.yaml           # Kubernetes Service
│   ├── configmap.yaml         # Configuration data
│   ├── secret.yaml            # Secret data (if needed)
│   └── hpa.yaml               # Horizontal Pod Autoscaler
└── README.md                  # This file
```

## Installation

### Development Environment

```bash
# Install the chart for development
helm install node-kube-app ./helm/node-kube-app \
  --values ./helm/node-kube-app/values-dev.yaml \
  --set image.repository=your-registry/node-kube-app \
  --set image.tag=dev \
  --namespace default

# Or upgrade if already installed
helm upgrade node-kube-app ./helm/node-kube-app \
  --values ./helm/node-kube-app/values-dev.yaml \
  --set image.repository=your-registry/node-kube-app \
  --set image.tag=dev \
  --namespace default
```

### Production Environment

```bash
# Install the chart for production
helm install node-kube-app ./helm/node-kube-app \
  --values ./helm/node-kube-app/values-prod.yaml \
  --set image.repository=your-registry/node-kube-app \
  --set image.tag=latest \
  --namespace default

# Or upgrade if already installed
helm upgrade node-kube-app ./helm/node-kube-app \
  --values ./helm/node-kube-app/values-prod.yaml \
  --set image.repository=your-registry/node-kube-app \
  --set image.tag=latest \
  --namespace default
```

## Configuration

### Key Configuration Values

| Parameter | Description | Default |
|-----------|-------------|---------|
| `replicaCount` | Number of replicas | `2` |
| `image.repository` | Container image repository | `node-kube-app` |
| `image.tag` | Container image tag | `latest` |
| `image.pullPolicy` | Image pull policy | `IfNotPresent` |
| `service.type` | Kubernetes service type | `ClusterIP` |
| `service.port` | Service port | `80` |
| `service.targetPort` | Container port | `3000` |
| `resources.limits.cpu` | CPU limit | `500m` |
| `resources.limits.memory` | Memory limit | `512Mi` |
| `resources.requests.cpu` | CPU request | `250m` |
| `resources.requests.memory` | Memory request | `256Mi` |
| `autoscaling.enabled` | Enable HPA | `true` |
| `autoscaling.minReplicas` | Minimum replicas | `2` |
| `autoscaling.maxReplicas` | Maximum replicas | `10` |

### Environment-Specific Configurations

#### Development (`values-dev.yaml`)
- Single replica for cost efficiency
- Lower resource limits
- Debug logging enabled
- More lenient health checks
- Auto-scaling disabled

#### Production (`values-prod.yaml`)
- Multiple replicas for high availability
- Higher resource limits
- Info-level logging
- Strict health checks
- Auto-scaling enabled
- Security contexts configured
- Pod anti-affinity rules

## Testing the Deployment

### 1. Validate the Chart

```bash
# Lint the chart
helm lint ./helm/node-kube-app

# Dry run to see what would be deployed
helm install node-kube-app ./helm/node-kube-app \
  --values ./helm/node-kube-app/values-dev.yaml \
  --dry-run --debug
```

### 2. Deploy Locally

```bash
# Deploy to local cluster (minikube, kind, etc.)
helm install node-kube-app ./helm/node-kube-app \
  --values ./helm/node-kube-app/values-dev.yaml \
  --set image.repository=node-kube-app \
  --set image.tag=latest
```

### 3. Verify Deployment

```bash
# Check Helm release status
helm status node-kube-app

# Check pods
kubectl get pods -l app.kubernetes.io/name=node-kube-app

# Check services
kubectl get services -l app.kubernetes.io/name=node-kube-app

# Check HPA (if enabled)
kubectl get hpa -l app.kubernetes.io/name=node-kube-app

# View logs
kubectl logs -l app.kubernetes.io/name=node-kube-app
```

### 4. Test Application

```bash
# Port forward to test locally
kubectl port-forward service/node-kube-app 8080:80

# Test endpoints
curl http://localhost:8080/health
curl http://localhost:8080/ready
curl http://localhost:8080/hello
```

## Customization

### Override Values

You can override any value using `--set` flags:

```bash
helm install node-kube-app ./helm/node-kube-app \
  --set replicaCount=3 \
  --set image.tag=v1.2.3 \
  --set resources.limits.memory=1Gi
```

### Custom Values File

Create your own values file:

```yaml
# my-values.yaml
replicaCount: 5
image:
  tag: "v1.0.0"
resources:
  limits:
    cpu: 1000m
    memory: 1Gi
```

```bash
helm install node-kube-app ./helm/node-kube-app \
  --values my-values.yaml
```

## Uninstallation

```bash
# Uninstall the release
helm uninstall node-kube-app

# Verify removal
kubectl get pods -l app.kubernetes.io/name=node-kube-app
```

## Troubleshooting

### Common Issues

1. **Image Pull Errors**
   ```bash
   # Check if image exists and is accessible
   kubectl describe pod <pod-name>
   ```

2. **Pod Not Ready**
   ```bash
   # Check pod logs
   kubectl logs <pod-name>
   
   # Check pod events
   kubectl describe pod <pod-name>
   ```

3. **Service Not Accessible**
   ```bash
   # Check service endpoints
   kubectl get endpoints
   
   # Check if pods are ready
   kubectl get pods -o wide
   ```

### Debug Commands

```bash
# Get all resources created by the chart
kubectl get all -l app.kubernetes.io/name=node-kube-app

# Check Helm release history
helm history node-kube-app

# Rollback to previous version
helm rollback node-kube-app 1
```

## CI/CD Integration

This chart is automatically deployed via GitHub Actions when code is pushed to:
- `develop` branch → Development environment
- `main` branch → Production environment

The CI/CD pipeline:
1. Builds and pushes Docker images to ECR
2. Uses Helm to deploy/upgrade the application
3. Verifies the deployment

## Monitoring

The application exposes metrics and health endpoints:
- `/health` - Liveness probe endpoint
- `/ready` - Readiness probe endpoint
- `/metrics` - Prometheus metrics (if enabled)

CloudWatch monitoring is configured at the infrastructure level to track:
- CPU and memory usage
- Request rates and response times
- Error rates and availability
