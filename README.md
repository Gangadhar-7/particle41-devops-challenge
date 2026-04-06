# Particle41 DevOps Challenge

A minimal microservice (**SimpleTimeService**) deployed on AWS EKS, built with Python/Flask and provisioned with Terraform — including a comprehensive addons layer for production-grade tooling.

## Repository Structure

```
.
├── .github/workflows/          # CI/CD pipeline
│   └── ci.yml                  # GitHub Actions: build, test, push Docker image
├── app/                        # Application source, Dockerfile, and K8s manifest
│   ├── app.py                  # Flask web server (SimpleTimeService)
│   ├── requirements.txt        # Python dependencies
│   ├── Dockerfile              # Multi-stage Docker build (non-root)
│   └── microservice.yml        # K8s Deployment + Service + Fluentbit sidecar
├── terraform/                  # Infrastructure as Code (root module)
│   ├── main.tf                 # Root module — orchestrates all modules
│   ├── variables.tf            # Root-level input variables (incl. addon toggles)
│   ├── terraform.tfvars        # Default variable values
│   ├── outputs.tf              # Root-level outputs
│   ├── providers.tf            # AWS, Kubernetes, Helm provider configuration
│   ├── versions.tf             # Version constraints + S3 backend (commented)
│   └── modules/
│       ├── networking/         # VPC, subnets, NAT gateway
│       ├── eks-cluster/        # EKS cluster and managed node group
│       ├── kubernetes-app/     # SimpleTimeService deployment + Fluentbit sidecar
│       ├── bootstrap/          # One-time: S3 bucket + DynamoDB for remote state
│       └── addons/             # Cluster add-ons (each toggleable)
│           ├── argocd/         # ArgoCD GitOps controller
│           ├── aws-load-balancer-controller/  # ALB/NLB Ingress controller (IRSA)
│           ├── efs-csi-driver/ # EFS CSI Driver for persistent storage (IRSA)
│           ├── prometheus/     # Prometheus + Grafana monitoring stack
│           └── newrelic/       # New Relic observability (optional)
└── README.md
```

---

## Prerequisites

| Tool | Version | Install |
|------|---------|---------|
| **Docker** | 20+ | [docker.com](https://docs.docker.com/get-docker/) |
| **kubectl** | 1.28+ | [kubernetes.io](https://kubernetes.io/docs/tasks/tools/) |
| **Terraform** | 1.6+ | [terraform.io](https://developer.hashicorp.com/terraform/downloads) |
| **AWS CLI** | 2.x | [aws.amazon.com](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) |

---

## Task 1 — SimpleTimeService

### What it does

A lightweight Python/Flask web server that returns the current UTC timestamp and the visitor's IP address as JSON:

```json
{
  "timestamp": "2026-04-07T12:00:00.000000+00:00",
  "ip": "203.0.113.42"
}
```

### Build and push the Docker image

```bash
cd app

# Build
docker build -t particle41/simpletimeservice:1.0.0 .

# Test locally
docker run -p 8080:8080 particle41/simpletimeservice:1.0.0
# Visit http://localhost:8080 to verify

# Tag for ECR Public
docker tag particle41/simpletimeservice:1.0.0 public.ecr.aws/x9d8x9g6/particle41/simpletimeservice:1.0.0

# Push to ECR Public (requires AWS CLI authentication)
aws ecr-public get-login-password --region us-east-1 | docker login --username AWS --password-stdin public.ecr.aws/x9d8x9g6
docker push public.ecr.aws/x9d8x9g6/particle41/simpletimeservice:1.0.0
```

### Deploy to Kubernetes (standalone manifest)

```bash
kubectl apply -f app/microservice.yml
```

Verify the deployment:

```bash
kubectl get deployments
kubectl get services

# Port-forward to test locally
kubectl port-forward svc/simpletimeservice 8080:80
curl http://localhost:8080
```

---

## Task 2 — Terraform EKS Infrastructure

### AWS Authentication

Configure your AWS credentials before running Terraform. **Do not hardcode credentials in any file.**

Option A — AWS CLI:
```bash
aws configure
# Enter your Access Key ID, Secret Access Key, and region (ap-south-1)
```

Option B — Environment variables:
```bash
export AWS_ACCESS_KEY_ID="your-access-key"
export AWS_SECRET_ACCESS_KEY="your-secret-key"
export AWS_DEFAULT_REGION="ap-south-1"
```

### Deploy the infrastructure

```bash
cd terraform

# Initialize Terraform (downloads providers and modules)
terraform init

# Review the execution plan
terraform plan

# Create the infrastructure
terraform apply
```

This creates:
- A **VPC** with 2 public subnets, 2 private subnets, and a NAT gateway
- An **EKS cluster** with 2 `m6a.large` worker nodes on private subnets
- **SimpleTimeService** deployed to the cluster (with Fluentbit sidecar)
- **Cluster addons**: ArgoCD, AWS LBC, EFS CSI Driver, Prometheus + Grafana (all toggleable)

### Connect kubectl to the cluster

After `terraform apply` completes, configure kubectl:

```bash
aws eks update-kubeconfig --region ap-south-1 --name particle41-eks-cluster
```

### Addon toggle variables

Each addon can be independently enabled/disabled in `terraform.tfvars`:

| Variable | Default | Description |
|----------|---------|-------------|
| `enable_argocd` | `true` | ArgoCD GitOps controller |
| `enable_aws_lbc` | `true` | AWS Load Balancer Controller (creates IAM role via IRSA) |
| `enable_efs_csi` | `true` | EFS CSI Driver (creates IAM role via IRSA) |
| `enable_prometheus` | `true` | kube-prometheus-stack (Prometheus + Grafana) |
| `enable_newrelic` | `false` | New Relic nri-bundle (requires `newrelic_license_key`) |

### Tear down

To destroy all infrastructure and avoid ongoing charges:

```bash
cd terraform
terraform destroy
```

---

## Extra Credit

### Application Deployment via Terraform

The `modules/kubernetes-app/` module uses the Kubernetes Terraform provider to deploy the SimpleTimeService directly to the EKS cluster during `terraform apply`. This ensures the application is deployed as part of the infrastructure provisioning — no separate `kubectl apply` step needed.

### Cluster Addons Layer

All addons live under `terraform/modules/addons/` and follow a consistent pattern:

- **ArgoCD** (`modules/addons/argocd/`): GitOps continuous delivery tool. Access via:
  ```bash
  kubectl port-forward svc/argo-cd-argocd-server 8443:443 -n argocd
  # Get admin password: kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d
  ```

- **AWS Load Balancer Controller** (`modules/addons/aws-load-balancer-controller/`): Provisions ALB/NLB resources from Kubernetes Ingress/Service objects. Includes full IRSA setup — IAM policy fetched from the upstream repo, IAM role with OIDC trust, and service account annotation.

- **EFS CSI Driver** (`modules/addons/efs-csi-driver/`): Enables EFS-backed PersistentVolumes for stateful workloads. Includes full IRSA setup.

- **Prometheus + Grafana** (`modules/addons/prometheus/`): Installs the `kube-prometheus-stack` Helm chart into a `monitoring` namespace:
  ```bash
  kubectl port-forward svc/prometheus-grafana 3000:80 -n monitoring
  # Open http://localhost:3000 (admin / particle41)
  ```

- **New Relic** (`modules/addons/newrelic/`): Installs the `nri-bundle` Helm chart for full cluster observability. Disabled by default; set `enable_newrelic = true` and provide the license key.

### Fluentbit Sidecar

Both the Terraform deployment and the standalone K8s manifest include a **Fluentbit sidecar** container alongside the main application. This demonstrates the sidecar pattern for centralized log collection — Fluentbit tails logs and forwards them to stdout (easily configurable for CloudWatch, Elasticsearch, etc.).

### Remote Terraform Backend (S3 + DynamoDB)

A bootstrap module (`terraform/modules/bootstrap/`) creates the S3 bucket and DynamoDB table required for remote state management:

```bash
# One-time bootstrap (creates the S3 bucket and DynamoDB table)
cd terraform/modules/bootstrap
terraform init && terraform apply

# Then uncomment the backend block in terraform/versions.tf
# and re-initialize the main project:
cd ../../
terraform init -migrate-state
```

This provides:
- **S3** for encrypted, versioned state storage
- **DynamoDB** for state locking to prevent concurrent modifications

### CI/CD Pipeline (GitHub Actions)

The `.github/workflows/ci.yml` pipeline automatically:
1. Builds the Docker image on every push to `main` (when `app/` files change)
2. Verifies the container runs as a **non-root user**
3. Pushes the image to **ECR Public** with a commit-SHA tag and `latest`

To enable, add these secrets in your GitHub repo settings:
- `AWS_ACCESS_KEY_ID`
- `AWS_SECRET_ACCESS_KEY`

### Pod Best Practices

The Kubernetes manifest includes:
- **Resource requests and limits** (CPU + memory) for predictable scheduling
- **Liveness and readiness probes** for automatic health checking and recovery
- **Explicit image version tags** (`1.0.0`) instead of `latest` for reproducibility

---

## Design Decisions

- **Python + Flask + Gunicorn**: Minimal footprint, production-grade WSGI server, well-suited for a simple JSON service.
- **Multi-stage Docker build**: Keeps the final image small by separating dependency installation from the runtime image.
- **Non-root container**: The app runs as `appuser` — a security best practice.
- **ClusterIP service**: Exposes the service internally within the cluster (no external LoadBalancer as specified).
- **Private node group**: Worker nodes run in private subnets with internet access via NAT gateway, reducing the attack surface.
- **Modular Terraform**: Custom modules for networking, EKS, app deployment, and each addon — encapsulate complexity and enable reuse.
- **Toggleable addons**: Each addon uses `count` to enable/disable without touching code.
- **IRSA (IAM Roles for Service Accounts)**: LBC and EFS CSI use OIDC-based trust policies instead of node-level IAM permissions.
- **Official Terraform modules**: Wraps `terraform-aws-modules/vpc` and `terraform-aws-modules/eks` for community-backed best practices.
- **Cluster creator admin**: `enable_cluster_creator_admin_permissions = true` grants kubectl access to whoever runs `terraform apply`.
