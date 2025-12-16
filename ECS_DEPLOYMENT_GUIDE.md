# ECS Fargate Strapi Deployment Guide

## Overview
This project deploys Strapi CMS on AWS ECS Fargate with full infrastructure-as-code (Terraform) and automated CI/CD pipeline using GitHub Actions.

## Architecture

### Infrastructure Components
- **VPC**: Custom VPC with public/private subnets across 2 availability zones
- **ALB**: Application Load Balancer for traffic distribution
- **ECS Fargate**: Serverless container orchestration (2 tasks minimum, scales up to 4)
- **RDS PostgreSQL**: Managed database (db.t3.micro, free tier eligible)
- **S3**: File uploads storage with versioning and encryption
- **DynamoDB**: Session management with TTL
- **CloudWatch**: Logging and monitoring
- **ECR**: Docker image registry
- **IAM**: Fine-grained access control for ECS tasks

### Network Architecture
```
┌─────────────────────────────────────────────┐
│              Internet (0.0.0.0/0)            │
└────────────────────┬────────────────────────┘
                     │
                     ▼
          ┌──────────────────────┐
          │   Internet Gateway   │
          └──────────────────────┘
                     │
        ┌────────────┼────────────┐
        ▼            ▼            ▼
    Public Subnet 1  Public Subnet 2
    ┌─────────────┐  ┌─────────────┐
    │    NAT      │  │    NAT      │
    │  Gateway 1  │  │  Gateway 2  │
    └──────┬──────┘  └──────┬──────┘
           │                │
    ┌──────▼──────┐  ┌──────▼──────┐
    │   Private   │  │   Private   │
    │  Subnet 1   │  │  Subnet 2   │
    │             │  │             │
    │ ECS Tasks   │  │ ECS Tasks   │
    │ (ALB TG)    │  │ (ALB TG)    │
    └─────┬───────┘  └─────┬───────┘
          │                │
          └────────┬───────┘
                   ▼
          ┌──────────────────┐
          │ RDS PostgreSQL   │
          │ (Private Subnet) │
          └──────────────────┘
```

## Prerequisites

1. **AWS Account** with appropriate permissions (EC2, ECS, RDS, S3, DynamoDB, IAM)
2. **Terraform** v1.0+ installed
3. **AWS CLI** configured with credentials
4. **Git** and **GitHub** account
5. **Docker** installed locally (for local testing)

## Deployment Steps

### 1. Configure AWS Credentials

Set your AWS credentials as environment variables:

```powershell
# PowerShell
$env:AWS_ACCESS_KEY_ID = "your-access-key"
$env:AWS_SECRET_ACCESS_KEY = "your-secret-key"
$env:AWS_REGION = "ap-south-1"

# Bash
export AWS_ACCESS_KEY_ID="your-access-key"
export AWS_SECRET_ACCESS_KEY="your-secret-key"
export AWS_REGION="ap-south-1"
```

### 2. Deploy Infrastructure with Terraform

```bash
cd terraform

# Initialize Terraform
terraform init

# Review the plan
terraform plan

# Apply the configuration
terraform apply

# Get outputs
terraform output
```

**Key outputs to note:**
- `alb_url`: URL to access Strapi application
- `ecr_repository_url`: ECR repository for Docker images
- `ecs_cluster_name`: ECS cluster name
- `ecs_service_name`: ECS service name

### 3. Create GitHub Repository

1. Go to [GitHub](https://github.com/new)
2. Create a new repository (e.g., `strapi-ecs-fargate`)
3. Clone locally or push existing code

### 4. Push Code to GitHub

```bash
git remote add origin https://github.com/your-username/strapi-ecs-fargate.git
git branch -M main
git push -u origin main
```

### 5. Configure GitHub Actions Secrets

Go to your repository → **Settings** → **Secrets and variables** → **Actions**

Add these secrets:
- `AWS_ACCESS_KEY_ID`: Your AWS access key
- `AWS_SECRET_ACCESS_KEY`: Your AWS secret key

### 6. Trigger the CI/CD Pipeline

The GitHub Actions workflow will automatically trigger when you push to the `main` branch with changes to:
- `src/`
- `package*.json`
- `Dockerfile.ecs`
- `.github/workflows/ecs-deploy.yml`

**Manual trigger:**
Go to **Actions** → **CI/CD - Build, Push to ECR, and Update ECS** → **Run workflow**

## GitHub Actions Workflow

### Workflow Steps

1. **Checkout Code**: Clone the repository
2. **AWS Credentials**: Configure AWS credentials from secrets
3. **ECR Login**: Authenticate to Amazon ECR
4. **Build Image**: Build Docker image with tags (latest + commit SHA)
5. **Push to ECR**: Push both image tags to ECR repository
6. **Get Task Definition**: Retrieve current ECS task definition
7. **Update Task Definition**: Register new task definition with new image
8. **Update ECS Service**: Update service to use new task definition with force-new-deployment
9. **Wait for Stabilization**: Wait for ECS service to reach stable state
10. **Health Check**: Verify Strapi is responding at `/admin` endpoint

### Workflow Outputs

The workflow provides:
- Image URI and tag
- Task definition ARN and revision number
- Service status and deployment status
- Running task count
- ALB DNS name for accessing Strapi

## Accessing Strapi

After successful deployment:

1. Get the ALB DNS name:
```bash
terraform output alb_url
```

2. Access Strapi:
   - **Admin Panel**: `http://<ALB-DNS>/admin`
   - **API**: `http://<ALB-DNS>/api`

3. Create initial admin account on first access

## Scaling

The ECS service is configured with auto-scaling:

- **Min Capacity**: 1 task
- **Desired Count**: 2 tasks
- **Max Capacity**: 4 tasks
- **CPU Scaling**: Target 70% utilization
- **Memory Scaling**: Target 80% utilization

To manually scale:

```bash
aws ecs update-service \
  --cluster strapi-ecs-cluster \
  --service strapi-ecs-service \
  --desired-count 3 \
  --region ap-south-1
```

## Monitoring

### CloudWatch Logs

View ECS logs:

```bash
aws logs tail /ecs/strapi --follow --region ap-south-1
```

Or via AWS Console:
- Go to CloudWatch → Log Groups → `/ecs/strapi`

### ECS Service Health

Check service status:

```bash
aws ecs describe-services \
  --cluster strapi-ecs-cluster \
  --services strapi-ecs-service \
  --region ap-south-1
```

## Troubleshooting

### Tasks not starting

1. Check CloudWatch logs: `/ecs/strapi`
2. Verify database connectivity
3. Check security group rules
4. Verify IAM task role permissions

### Image not updating

1. Ensure GitHub Actions secrets are configured
2. Check workflow run logs in Actions tab
3. Verify ECR repository permissions
4. Confirm task definition was registered successfully

### Database connection issues

1. Verify RDS endpoint is correct
2. Check RDS password
3. Verify ECS security group can access RDS security group
4. Check database credentials in ECS task environment variables

## Cleanup

To destroy all infrastructure:

```bash
cd terraform
terraform destroy
```

**Note**: This will delete:
- ECS cluster and services
- RDS database (final snapshot is created)
- S3 bucket (empty bucket)
- DynamoDB tables
- VPC and all networking resources
- CloudWatch log groups
- IAM roles

## Best Practices Implemented

1. **Security**:
   - Non-root user in Docker container
   - Private subnets for ECS tasks
   - IAM roles with least privilege
   - Secrets via GitHub Actions
   - RDS password in variables (sensitive)

2. **High Availability**:
   - Multi-AZ deployment (2 subnets)
   - ALB for load distribution
   - Auto-scaling based on CPU/Memory
   - Multiple running tasks

3. **Infrastructure as Code**:
   - 100% Terraform-managed
   - Modular configuration files
   - Clear variable definitions
   - Comprehensive outputs

4. **CI/CD**:
   - Automated builds on code push
   - Automatic image tagging (commit SHA)
   - Zero-downtime deployments
   - Automated health checks

## Cost Estimation (AWS Free Tier)

- **ECS Fargate**: 750 hours/month free (~$0.01/hour after)
- **RDS**: db.t3.micro 750 hours/month free (~$0.012/hour after)
- **S3**: 5GB storage free (~$0.023/GB after)
- **DynamoDB**: 25GB storage + 25M requests/month free
- **ECR**: 500MB storage free (~$0.10/GB after)
- **ALB**: ~$16/month
- **Data Transfer**: 1GB/month free

**Total estimated cost**: $20-30/month for production workload (outside free tier)

## Additional Resources

- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest)
- [AWS ECS Documentation](https://docs.aws.amazon.com/ecs/)
- [Strapi Documentation](https://docs.strapi.io/)
- [GitHub Actions Documentation](https://docs.github.com/en/actions)
