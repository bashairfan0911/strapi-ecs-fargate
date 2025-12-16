#!/usr/bin/env pwsh
# Quick Start Script for ECS Fargate Strapi Deployment (PowerShell)

$ErrorActionPreference = "Stop"

Write-Host "🚀 ECS Fargate Strapi - Quick Start" -ForegroundColor Green
Write-Host "===================================" -ForegroundColor Green

# Check prerequisites
Write-Host ""
Write-Host "📋 Checking prerequisites..." -ForegroundColor Blue

$prereqs = @("terraform", "aws", "git")
foreach ($cmd in $prereqs) {
    try {
        & $cmd --version > $null 2>&1
        Write-Host "✅ $cmd found" -ForegroundColor Green
    }
    catch {
        Write-Host "❌ $cmd not found. Please install $cmd." -ForegroundColor Red
        exit 1
    }
}

# AWS Configuration
Write-Host ""
Write-Host "🔐 AWS Configuration" -ForegroundColor Blue
Write-Host "-------------------" -ForegroundColor Blue

if ([string]::IsNullOrEmpty($env:AWS_REGION)) {
    $env:AWS_REGION = "ap-south-1"
    Write-Host "⚠️  AWS_REGION not set. Using default: $($env:AWS_REGION)" -ForegroundColor Yellow
}
else {
    Write-Host "✅ AWS_REGION: $($env:AWS_REGION)" -ForegroundColor Green
}

if ([string]::IsNullOrEmpty($env:AWS_ACCESS_KEY_ID)) {
    $env:AWS_ACCESS_KEY_ID = Read-Host "Enter your AWS Access Key ID"
}

if ([string]::IsNullOrEmpty($env:AWS_SECRET_ACCESS_KEY)) {
    $env:AWS_SECRET_ACCESS_KEY = Read-Host "Enter your AWS Secret Access Key" -AsSecureString
    $env:AWS_SECRET_ACCESS_KEY = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto([System.Runtime.InteropServices.Marshal]::SecureStringToCoTaskMemUnicode($env:AWS_SECRET_ACCESS_KEY))
}

# Verify AWS credentials
Write-Host ""
Write-Host "Verifying AWS credentials..."
try {
    $identity = aws sts get-caller-identity --output json | ConvertFrom-Json
    $ACCOUNT_ID = $identity.Account
    Write-Host "✅ AWS credentials valid (Account: $ACCOUNT_ID)" -ForegroundColor Green
}
catch {
    Write-Host "❌ AWS credentials invalid. Please check your credentials." -ForegroundColor Red
    exit 1
}

# Deploy Infrastructure
Write-Host ""
Write-Host "🏗️  Deploying Infrastructure with Terraform" -ForegroundColor Blue
Write-Host "==========================================" -ForegroundColor Blue

Push-Location terraform

if (-not (Test-Path ".terraform")) {
    Write-Host "Initializing Terraform..." -ForegroundColor Cyan
    terraform init
}

Write-Host ""
Write-Host "Running terraform plan..." -ForegroundColor Cyan
terraform plan

$APPLY_CONFIRM = Read-Host "Do you want to apply this plan? (yes/no)"

if ($APPLY_CONFIRM -ne "yes") {
    Write-Host "❌ Deployment cancelled." -ForegroundColor Red
    exit 1
}

Write-Host "Applying Terraform configuration..." -ForegroundColor Cyan
terraform apply -auto-approve

# Get outputs
Write-Host ""
Write-Host "📋 Deployment Outputs" -ForegroundColor Blue
Write-Host "===================="  -ForegroundColor Blue
terraform output

$ALB_URL = terraform output -raw alb_url
$ECR_URL = terraform output -raw ecr_repository_url

Pop-Location

# Git Configuration
Write-Host ""
Write-Host "📦 Git Repository Setup" -ForegroundColor Blue
Write-Host "======================" -ForegroundColor Blue

$GITHUB_REPO_URL = Read-Host "Enter your GitHub repository URL"

if (-not [string]::IsNullOrEmpty($GITHUB_REPO_URL)) {
    Write-Host "Adding remote origin: $GITHUB_REPO_URL" -ForegroundColor Cyan
    git remote add origin $GITHUB_REPO_URL 2>$null
    if ($LASTEXITCODE -ne 0) {
        git remote set-url origin $GITHUB_REPO_URL
    }
    
    Write-Host "Pushing code to GitHub..." -ForegroundColor Cyan
    git push -u origin main
    
    Write-Host ""
    Write-Host "✅ Code pushed to GitHub" -ForegroundColor Green
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Yellow
    Write-Host "1. Go to: $GITHUB_REPO_URL/settings/secrets/actions" -ForegroundColor Yellow
    Write-Host "2. Add these secrets:" -ForegroundColor Yellow
    Write-Host "   - AWS_ACCESS_KEY_ID: $($env:AWS_ACCESS_KEY_ID)" -ForegroundColor Yellow
    Write-Host "   - AWS_SECRET_ACCESS_KEY: (paste your secret key)" -ForegroundColor Yellow
    Write-Host ""
}
else {
    Write-Host "⚠️  Skipping GitHub setup. You can push manually later." -ForegroundColor Yellow
}

# Summary
Write-Host ""
Write-Host "✅ Deployment Complete!" -ForegroundColor Green
Write-Host "=======================" -ForegroundColor Green
Write-Host ""
Write-Host "📊 Access Strapi:" -ForegroundColor Cyan
Write-Host "   - Admin Panel: $ALB_URL/admin" -ForegroundColor Green
Write-Host "   - API: $ALB_URL/api" -ForegroundColor Green
Write-Host ""
Write-Host "🐳 Docker Registry:" -ForegroundColor Cyan
Write-Host "   - ECR: $ECR_URL" -ForegroundColor Green
Write-Host ""
Write-Host "📖 Documentation:" -ForegroundColor Cyan
Write-Host "   - See ECS_DEPLOYMENT_GUIDE.md for detailed instructions" -ForegroundColor Green
Write-Host ""
Write-Host "🔄 CI/CD Pipeline:" -ForegroundColor Cyan
Write-Host "   - Workflow: .github/workflows/ecs-deploy.yml" -ForegroundColor Green
Write-Host "   - Triggered on: Push to main with changes to src/, package*.json, or Dockerfile.ecs" -ForegroundColor Green
Write-Host ""
