#!/bin/bash
# Quick Start Script for ECS Fargate Strapi Deployment

set -e

echo "🚀 ECS Fargate Strapi - Quick Start"
echo "===================================="

# Check prerequisites
echo ""
echo "📋 Checking prerequisites..."

if ! command -v terraform &> /dev/null; then
    echo "❌ Terraform not found. Please install Terraform."
    exit 1
fi

if ! command -v aws &> /dev/null; then
    echo "❌ AWS CLI not found. Please install AWS CLI."
    exit 1
fi

if ! command -v git &> /dev/null; then
    echo "❌ Git not found. Please install Git."
    exit 1
fi

echo "✅ All prerequisites found"

# AWS Configuration
echo ""
echo "🔐 AWS Configuration"
echo "-------------------"

if [ -z "$AWS_REGION" ]; then
    AWS_REGION="ap-south-1"
    echo "⚠️  AWS_REGION not set. Using default: $AWS_REGION"
else
    echo "✅ AWS_REGION: $AWS_REGION"
fi

if [ -z "$AWS_ACCESS_KEY_ID" ]; then
    echo "❌ AWS_ACCESS_KEY_ID not set."
    read -p "Enter your AWS Access Key ID: " AWS_ACCESS_KEY_ID
    export AWS_ACCESS_KEY_ID
fi

if [ -z "$AWS_SECRET_ACCESS_KEY" ]; then
    echo "❌ AWS_SECRET_ACCESS_KEY not set."
    read -sp "Enter your AWS Secret Access Key: " AWS_SECRET_ACCESS_KEY
    export AWS_SECRET_ACCESS_KEY
    echo ""
fi

# Verify AWS credentials
echo ""
echo "Verifying AWS credentials..."
if aws sts get-caller-identity &> /dev/null; then
    ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
    echo "✅ AWS credentials valid (Account: $ACCOUNT_ID)"
else
    echo "❌ AWS credentials invalid. Please check your credentials."
    exit 1
fi

# Deploy Infrastructure
echo ""
echo "🏗️  Deploying Infrastructure with Terraform"
echo "==========================================="

cd terraform

if [ ! -d ".terraform" ]; then
    echo "Initializing Terraform..."
    terraform init
fi

echo ""
echo "Running terraform plan..."
terraform plan

read -p "Do you want to apply this plan? (yes/no): " APPLY_CONFIRM

if [ "$APPLY_CONFIRM" != "yes" ]; then
    echo "❌ Deployment cancelled."
    exit 1
fi

echo "Applying Terraform configuration..."
terraform apply -auto-approve

# Get outputs
echo ""
echo "📋 Deployment Outputs"
echo "====================" 
terraform output

ALB_URL=$(terraform output -raw alb_url)
ECR_URL=$(terraform output -raw ecr_repository_url)

cd ..

# Git Configuration
echo ""
echo "📦 Git Repository Setup"
echo "======================"

read -p "Enter your GitHub repository URL: " GITHUB_REPO_URL

if [ ! -z "$GITHUB_REPO_URL" ]; then
    echo "Adding remote origin: $GITHUB_REPO_URL"
    git remote add origin "$GITHUB_REPO_URL" 2>/dev/null || git remote set-url origin "$GITHUB_REPO_URL"
    
    echo "Pushing code to GitHub..."
    git push -u origin main
    
    echo ""
    echo "✅ Code pushed to GitHub"
    echo ""
    echo "Next steps:"
    echo "1. Go to: $GITHUB_REPO_URL/settings/secrets/actions"
    echo "2. Add these secrets:"
    echo "   - AWS_ACCESS_KEY_ID: $AWS_ACCESS_KEY_ID"
    echo "   - AWS_SECRET_ACCESS_KEY: (paste your secret key)"
    echo ""
else
    echo "⚠️  Skipping GitHub setup. You can push manually later."
fi

# Summary
echo ""
echo "✅ Deployment Complete!"
echo "======================="
echo ""
echo "📊 Access Strapi:"
echo "   - Admin Panel: $ALB_URL/admin"
echo "   - API: $ALB_URL/api"
echo ""
echo "🐳 Docker Registry:"
echo "   - ECR: $ECR_URL"
echo ""
echo "📖 Documentation:"
echo "   - See ECS_DEPLOYMENT_GUIDE.md for detailed instructions"
echo ""
echo "🔄 CI/CD Pipeline:"
echo "   - Workflow: .github/workflows/ecs-deploy.yml"
echo "   - Triggered on: Push to main with changes to src/, package*.json, or Dockerfile.ecs"
echo ""
