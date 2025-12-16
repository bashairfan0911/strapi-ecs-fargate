# ECS Fargate Strapi Deployment - Complete Implementation

## ✅ What Has Been Created

### 1. **Terraform Infrastructure (IaC)**

#### Main Configuration (`terraform/ecs-main.tf`)
- **VPC**: Custom VPC with public/private subnets across 2 AZs
- **Networking**: Internet Gateway, NAT Gateways, Route Tables
- **Load Balancing**: Application Load Balancer with target group
- **ECS Fargate**: 
  - Cluster with Container Insights enabled
  - Task Definition (512 CPU, 1024 MB memory)
  - Service with 2 desired tasks, scales 1-4 tasks
- **Database**: RDS PostgreSQL (db.t3.micro, free tier eligible)
- **Storage**: S3 bucket for uploads (versioned, encrypted)
- **Sessions**: DynamoDB table with TTL
- **Registry**: ECR repository for Docker images
- **Logging**: CloudWatch log group at `/ecs/strapi`
- **Security**: IAM roles with least-privilege permissions
- **Auto-scaling**: CPU (70%) and Memory (80%) based scaling

#### Variables (`terraform/ecs-variables.tf`)
- `aws_region`: Default ap-south-1
- `db_password`: Database password (sensitive)
- `desired_count`: Default 2 ECS tasks
- `min_capacity`: Default 1 task
- `max_capacity`: Default 4 tasks

#### Outputs (`terraform/ecs-outputs.tf`)
- ALB DNS name and full URL
- ECS cluster and service names
- ECR repository URL
- RDS endpoint
- S3 bucket name
- DynamoDB table name
- CloudWatch log group
- VPC ID

### 2. **Docker Image**

#### Dockerfile (`Dockerfile.ecs`)
- **Base**: Node.js 20-alpine (lightweight)
- **Build Stage**: Installs dependencies, runs `npm run build`
- **Production Stage**: Only production dependencies
- **Health Check**: Curl-based health check at `/admin`
- **Security**: Non-root user (strapi:1001)
- **Exposed Port**: 1337 (Strapi default)

### 3. **CI/CD Pipeline**

#### GitHub Actions Workflow (`.github/workflows/ecs-deploy.yml`)

**Trigger**: Push to `main` with changes to:
- `src/**`
- `package*.json`
- `Dockerfile.ecs`
- `.github/workflows/ecs-deploy.yml`

**Steps**:
1. ✅ Checkout code
2. ✅ Configure AWS credentials from GitHub Secrets
3. ✅ Login to Amazon ECR
4. ✅ Build Docker image with tags:
   - `latest`
   - `<commit-SHA>` (for version tracking)
5. ✅ Push both tags to ECR repository
6. ✅ Retrieve current ECS task definition
7. ✅ Register new task definition with updated image URI
8. ✅ Update ECS service to use new task definition
9. ✅ **Force new deployment** (immediate rollout)
10. ✅ Wait for ECS service to stabilize
11. ✅ Verify health check at `/admin` endpoint
12. ✅ Generate deployment summary (GitHub Step Summary)

**Outputs**:
- Image URI and tag
- Task definition ARN and revision
- Service status
- Running task count
- ALB DNS for accessing application

### 4. **Documentation**

#### ECS Deployment Guide (`ECS_DEPLOYMENT_GUIDE.md`)
- Complete architecture overview with diagram
- Prerequisites and installation steps
- Step-by-step deployment instructions
- GitHub Actions workflow explanation
- Scaling and monitoring guides
- Troubleshooting section
- Cost estimation for AWS Free Tier

#### Quick Start Scripts
- `quick-start.sh`: Bash script for Linux/Mac
- `quick-start.ps1`: PowerShell script for Windows

Both scripts:
- ✅ Check prerequisites (Terraform, AWS CLI, Git)
- ✅ Verify AWS credentials
- ✅ Deploy infrastructure via Terraform
- ✅ Output Terraform values
- ✅ Setup GitHub remote
- ✅ Push code to GitHub
- ✅ Display next steps for GitHub Actions setup

## 🚀 How to Deploy

### Option 1: Quick Start (Automated)

**PowerShell (Windows)**:
```powershell
.\quick-start.ps1
```

**Bash (Linux/Mac)**:
```bash
chmod +x quick-start.sh
./quick-start.sh
```

### Option 2: Manual Deployment

**1. Deploy Infrastructure**:
```bash
cd terraform
terraform init
terraform plan
terraform apply
terraform output  # Note the outputs, especially alb_url and ecr_repository_url
```

**2. Create GitHub Repository**:
- Create new repo on GitHub (e.g., `strapi-ecs-fargate`)
- Clone or add remote

**3. Push Code**:
```bash
git remote add origin https://github.com/your-username/strapi-ecs-fargate.git
git push -u origin main
```

**4. Configure GitHub Secrets**:
1. Go to: `https://github.com/your-username/strapi-ecs-fargate/settings/secrets/actions`
2. Add:
   - `AWS_ACCESS_KEY_ID`: Your AWS access key
   - `AWS_SECRET_ACCESS_KEY`: Your AWS secret key

**5. Trigger Deployment**:
- Push code changes to `main` branch
- Or manually trigger workflow from Actions tab

## 📋 Workflow Summary

```
CODE PUSH → GitHub Actions Workflow
   ↓
   ├─ Build Docker image
   ├─ Tag: latest + commit-sha
   ├─ Push to ECR
   ├─ Get current task definition
   ├─ Create new task definition (new image)
   ├─ Update ECS service
   ├─ Force new deployment
   ├─ Wait for stabilization
   ├─ Health check
   └─ Summary report

RESULT: Strapi running on ECS Fargate with new code/image
```

## 🏗️ Infrastructure Benefits

### High Availability
- ✅ Multi-AZ deployment (2 availability zones)
- ✅ Load balancing with ALB
- ✅ Auto-scaling (1-4 tasks)
- ✅ Health checks and replacement

### Security
- ✅ Private subnets for ECS tasks
- ✅ Security groups with least privilege
- ✅ IAM roles for granular permissions
- ✅ Secrets in GitHub (not in code)
- ✅ Non-root Docker user
- ✅ RDS in private subnet

### Scalability
- ✅ ECS Fargate (serverless)
- ✅ Auto-scaling based on CPU (70%) and Memory (80%)
- ✅ Load balancer distribution
- ✅ Managed database (RDS)

### Cost Effective (AWS Free Tier)
- ✅ ECS Fargate: 750 hours/month
- ✅ RDS: db.t3.micro with 750 hours/month
- ✅ S3: 5GB free
- ✅ DynamoDB: 25GB + 25M requests free
- ✅ ECR: 500MB free
- **Estimated monthly cost**: $20-30/month (outside free tier)

### Fully Automated
- ✅ Zero-touch deployment via GitHub Actions
- ✅ Automatic image builds and pushes
- ✅ Automatic ECS task definition updates
- ✅ No manual container restart needed

## 📊 Architecture Highlights

### Task Definition
```yaml
Family: strapi-ecs-task
CPU: 512
Memory: 1024 MB
Network: awsvpc (required for Fargate)
Execution Role: ECS task execution
Task Role: S3 + DynamoDB permissions
Container: strapi:1337
Logging: CloudWatch /ecs/strapi
```

### Service Configuration
```yaml
Cluster: strapi-ecs-cluster
Desired Count: 2
Launch Type: FARGATE
Network: Private subnets (10.0.11.0/24, 10.0.12.0/24)
Load Balancer: ALB on port 80 → Tasks on port 1337
Auto Scaling: 1-4 tasks, CPU 70%, Memory 80%
```

### Database
```yaml
Engine: PostgreSQL 15.3
Instance: db.t3.micro
Storage: 20GB gp3, encrypted
Backup: Enabled
Location: Private subnet
Security: RDS security group from ECS
```

## 🔄 Continuous Deployment Flow

1. **Developer commits code** to `main` branch
2. **GitHub Actions triggered** automatically
3. **Docker image built** in ubuntu-latest runner
4. **Image tagged**: `latest` + `commit-sha`
5. **Image pushed** to ECR
6. **Task definition retrieved** from ECS
7. **New task definition registered** with new image
8. **ECS service updated** with new task definition
9. **Force new deployment** (immediate update)
10. **Waiting for stability** (CloudWatch polling)
11. **Health check** (curl to /admin)
12. **Workflow summary** posted to GitHub
13. **All done!** Strapi now running new code

## 📝 Important Variables

### Terraform Variables
```hcl
aws_region        = "ap-south-1"
db_password        = "strapiECS2024!"  # Change this!
desired_count      = 2                 # Number of ECS tasks
min_capacity       = 1
max_capacity       = 4
```

### Environment Variables (in ECS Task)
```
NODE_ENV=production
DATABASE_CLIENT=postgres
DATABASE_HOST=strapi-ecs-db.xxx.rds.amazonaws.com
DATABASE_PORT=5432
DATABASE_NAME=strapi_db
DATABASE_USERNAME=strapi
DATABASE_PASSWORD=strapiECS2024!
HOST=0.0.0.0
PORT=1337
AWS_REGION=ap-south-1
AWS_S3_BUCKET=strapi-ecs-uploads-xxx
AWS_DYNAMODB_TABLE=strapi-ecs-sessions
```

## 🎯 Next Steps

1. **Deploy Infrastructure**:
   - Run `quick-start.ps1` or `quick-start.sh`
   - Or manually: `cd terraform && terraform apply`

2. **Push to GitHub**:
   - Create repository on GitHub
   - Add remote: `git remote add origin https://...`
   - Push: `git push -u origin main`

3. **Configure Secrets**:
   - Go to Settings → Secrets and variables → Actions
   - Add AWS_ACCESS_KEY_ID and AWS_SECRET_ACCESS_KEY

4. **Verify Deployment**:
   - Go to Actions tab
   - See workflow run completing
   - Check Strapi at ALB URL

5. **Create Admin Account**:
   - Visit `http://<alb-dns>/admin`
   - Create initial admin account

## 📚 Additional Commands

**View current service status**:
```bash
aws ecs describe-services \
  --cluster strapi-ecs-cluster \
  --services strapi-ecs-service \
  --region ap-south-1
```

**View CloudWatch logs**:
```bash
aws logs tail /ecs/strapi --follow --region ap-south-1
```

**View ECR images**:
```bash
aws ecr describe-images --repository-name strapi-ecs-app --region ap-south-1
```

**Manual task scaling**:
```bash
aws ecs update-service \
  --cluster strapi-ecs-cluster \
  --service strapi-ecs-service \
  --desired-count 3 \
  --region ap-south-1
```

**Cleanup**:
```bash
cd terraform
terraform destroy
```

---

**Status**: ✅ Ready for Deployment  
**Last Updated**: December 16, 2025  
**Version**: 1.0 (ECS Fargate)
