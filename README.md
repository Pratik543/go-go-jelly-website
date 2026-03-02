# Go Go Jelly Game Website 🍬

[![AWS](https://img.shields.io/badge/AWS-S3%20%7C%20CloudFront%20%7C%20CodePipeline-orange?logo=amazon-aws)](https://aws.amazon.com)
[![GitHub](https://img.shields.io/badge/GitHub-Integration-blue?logo=github)](https://github.com)
[![CI/CD](https://img.shields.io/badge/CI%2FCD-Automated-brightgreen)](https://github.com)

> Automated CI/CD pipeline for deploying static websites to AWS S3 using AWS CodePipeline. Implements continuous deployment with GitHub integration, automatically updating the hosted website whenever changes are pushed to the repository.

## 📋 Table of Contents

- [Overview](#-overview)
- [Architecture](#️-architecture)
- [Features](#-features)
- [Prerequisites](#-prerequisites)
- [Project Structure](#-project-structure)
- [Setup Instructions](#-setup-instructions)
- [Deployment](#-deployment)
- [Technologies Used](#️-technologies-used)
- [Configuration](#️-configuration)
- [Cost Estimation](#-cost-estimation)
- [Troubleshooting](#-troubleshooting)
- [Contributing](#-contributing)

## 🎯 Overview

This project demonstrates a fully automated static website deployment pipeline using AWS services. The pipeline automatically builds, tests, and deploys your static website to S3 with CloudFront CDN distribution whenever you push changes to your GitHub repository.

## 🏗️ Architecture

```
GitHub Repository
       ↓
AWS CodePipeline (Trigger on push)
       ↓
AWS CodeBuild (Build & Deploy)
       ↓
Amazon S3 (Static Hosting)
       ↓
CloudFront (CDN Distribution)
       ↓
End Users
```

### Architecture Components:

- **GitHub:** Source code repository with webhook integration
- **AWS CodePipeline:** Orchestrates the CI/CD workflow
- **AWS CodeBuild:** Builds and deploys static assets
- **Amazon S3:** Hosts static website files
- **CloudFront:** Global CDN for optimized content delivery
- **CloudFront Invalidation:** Automatic cache clearing on deployment

## ✨ Features

- ✅ **Automated Deployment** - Push to GitHub triggers automatic deployment
- ✅ **CloudFront CDN** - Global content delivery for optimal performance
- ✅ **Cache Invalidation** - Automatic CloudFront cache clearing after deployment
- ✅ **Version Control** - Full Git history and rollback capability
- ✅ **Cost Effective** - Serverless architecture with pay-as-you-go pricing
- ✅ **Secure** - HTTPS enabled through CloudFront
- ✅ **Infrastructure as Code** - Reproducible deployment configuration

## 📦 Prerequisites

Before you begin, ensure you have:

- **AWS Account** with appropriate permissions
- **GitHub Account** and repository
- **AWS CLI** installed and configured
- **Git** installed locally
- Basic knowledge of AWS services

### Required AWS Permissions:

```
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "s3:*",
        "cloudfront:*",
        "codepipeline:*",
        "codebuild:*",
        "iam:PassRole"
      ],
      "Resource": "*"
    }
  ]
}
```

## 📁 Project Structure

```
go-go-jelly-website/
├── index.html              # Main HTML file
├── style.css               # Stylesheet files          
├── script.js          # JavaScript files
├── images/
│   └── logo.png           # Image assets
├── buildspec.yml          # CodeBuild configuration (optional)
├── Dockerfile             # Container configuration (optional)
├── README.md              # Project documentation
└── .gitignore             # Git ignore rules
```

## 🚀 Setup Instructions

### Step 1: Clone the Repository

```
git clone https://github.com/your-username/aws-s3-codepipeline-automated-static-site-deployment.git
cd aws-s3-codepipeline-automated-static-site-deployment
```

### Step 2: Create S3 Bucket

```
aws s3 mb s3://your-unique-bucket-name --region us-east-1
aws s3 website s3://your-unique-bucket-name --index-document index.html
```

### Step 3: Configure S3 Bucket Policy

Create a bucket policy to allow public read access:

```
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "PublicReadGetObject",
      "Effect": "Allow",
      "Principal": "*",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::your-unique-bucket-name/*"
    }
  ]
}
```

### Step 4: Create CloudFront Distribution

```
aws cloudfront create-distribution \
  --origin-domain-name your-unique-bucket-name.s3.amazonaws.com \
  --default-root-object index.html
```

**Note the Distribution ID** - you'll need it for the buildspec.yml configuration.

### Step 5: Set Up CodePipeline

1. Navigate to **AWS CodePipeline** in the AWS Console
2. Click **Create Pipeline**
3. Configure:
   - **Pipeline name:** `go-go-jelly-static-website-pipeline`
   - **Source provider:** GitHub (v2)
   - **Repository:** Select your repository
   - **Branch:** `main`
4. **Build stage:** AWS CodeBuild
   - Create new build project or use existing
5. **Deploy stage:** Amazon S3
   - Select your S3 bucket

### Step 6: Configure CodeBuild Environment Variables

In your CodeBuild project settings, add:

- `CLOUDFRONT_DISTRIBUTION_ID`: Your CloudFront distribution ID
- `S3_BUCKET`: Your S3 bucket name
- `AWS_DEFAULT_REGION`: `us-east-1`

### Step 7: Update buildspec.yml

Ensure your `buildspec.yml` contains the correct bucket name and distribution ID (or references environment variables).

## 📤 Deployment

Once configured, deployment is automatic:

```
git add .
git commit -m "Update website content"
git push origin main
```

The pipeline will automatically:
1. Detect the push to GitHub
2. Trigger CodePipeline
3. Build the project using CodeBuild
4. Deploy to S3
5. Invalidate CloudFront cache
6. Make changes live globally

## 🛠️ Technologies Used

| Technology            | Purpose                                 |
| --------------------- | --------------------------------------- |
| **AWS S3**            | Static website hosting                  |
| **AWS CloudFront**    | Content delivery network (CDN)          |
| **AWS CodePipeline**  | CI/CD orchestration                     |
| **AWS CodeBuild**     | Build automation                        |
| **GitHub**            | Source code management                  |
| **Nginx (Optional)**  | Web server for containerized deployment |
| **Docker (Optional)** | Containerization                        |

## ⚙️ Configuration

### buildspec.yml

The `buildspec.yml` file defines the build process:

```
version: 0.2

env:
  variables:
    S3_BUCKET: "your-bucket-name"
    AWS_DEFAULT_REGION: "us-east-1"

phases:
  post_build:
    commands:
      - echo Deploying to S3...
      - aws s3 sync . s3://$S3_BUCKET --delete
      - echo Invalidating CloudFront cache...
      - aws cloudfront create-invalidation --distribution-id $CLOUDFRONT_DISTRIBUTION_ID --paths "/*"

artifacts:
  files:
    - '**/*'
```

### Environment Variables

Configure these in CodeBuild project settings:

- `CLOUDFRONT_DISTRIBUTION_ID` - Your CloudFront distribution ID
- `S3_BUCKET` - Your S3 bucket name
- `AWS_DEFAULT_REGION` - AWS region (e.g., us-east-1)

## 💰 Cost Estimation

Approximate monthly costs for this setup:

| Service           | Estimated Cost                               |
| ----------------- | -------------------------------------------- |
| **S3 Storage**    | $0.023/GB (~$0.50 for small sites)           |
| **CloudFront**    | First 1TB free, then $0.085/GB               |
| **CodePipeline**  | First pipeline free, $1/month per additional |
| **CodeBuild**     | 100 build minutes/month free                 |
| **Data Transfer** | First 1GB free, then $0.09/GB                |

**Total:** ~$1-5/month for small to medium traffic sites

## 🔧 Troubleshooting

### Pipeline Fails on Deploy

**Issue:** CodeBuild doesn't have S3 permissions

**Solution:** Add S3 permissions to CodeBuild service role:
```
{
  "Effect": "Allow",
  "Action": ["s3:*"],
  "Resource": ["arn:aws:s3:::your-bucket-name/*"]
}
```

### CloudFront Not Serving Updated Content

**Issue:** Cache not invalidated

**Solution:** Verify invalidation command in buildspec.yml and check IAM permissions:
```
{
  "Effect": "Allow",
  "Action": ["cloudfront:CreateInvalidation"],
  "Resource": "*"
}
```

### Build Fails with "Access Denied"

**Issue:** IAM role missing permissions

**Solution:** Ensure CodeBuild service role has required permissions for S3, CloudFront, and CloudWatch Logs.

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 👤 Author

**Pratik Gupta**

- X : [Pratik Gupta](https://x.com/PratikG67)
- GitHub: [Pratik543](https://github.com/Pratik543)
- LinkedIn: [Pratik Gupta](https://www.linkedin.com/in/pratik-k-gupta/)

## 🙏 Acknowledgments

- AWS Documentation for comprehensive guides

---

⭐ **Star this repository if you found it helpful!**

📧 **Questions?** Open an issue or contact me directly.

