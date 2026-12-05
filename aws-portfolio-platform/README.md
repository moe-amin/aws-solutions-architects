# AWS Portfolio Platform

### Secure Cloud Infrastructure · Infrastructure as Code · Automated Deployment

A production-deployed static portfolio platform built on AWS, provisioned with Terraform, and delivered through an automated GitHub Actions CI/CD pipeline.

The project demonstrates practical implementation of AWS cloud architecture, secure content delivery, identity federation, infrastructure automation, and deployment operations.

---

## Architecture Overview

![AWS Portfolio Platform Architecture](./docs/architecture/aws-architecture-diagram.png)

_End-to-end architecture covering AWS content delivery, Terraform infrastructure management, and automated website deployment._

## Project Highlights

| Capability              | Implementation                                        |
| ----------------------- | ----------------------------------------------------- |
| DNS Management          | Amazon Route 53                                       |
| Content Delivery        | Amazon CloudFront                                     |
| Website Hosting         | Private Amazon S3                                     |
| Origin Security         | CloudFront Origin Access Control (OAC)                |
| TLS Certificates        | AWS Certificate Manager                               |
| Infrastructure as Code  | Terraform                                             |
| CI/CD Automation        | GitHub Actions                                        |
| Workload Authentication | GitHub OIDC and AWS IAM                               |
| Terraform State         | Encrypted Amazon S3 remote backend with state locking |

## Architecture Design

### 1. Secure Website Delivery

The website is hosted in a private Amazon S3 bucket and delivered through Amazon CloudFront.

- Route 53 manages the custom domain.
- CloudFront provides global content delivery.
- Origin Access Control securely connects CloudFront to S3.
- AWS Certificate Manager provides HTTPS certificates.
- S3 Block Public Access prevents direct public access to the origin.

### 2. Infrastructure as Code

Terraform manages the AWS infrastructure through reusable modules.

The infrastructure is organized into separate components for:

- Amazon S3
- Amazon CloudFront
- Amazon Route 53
- AWS Certificate Manager
- AWS IAM and GitHub OIDC

A dedicated S3 backend stores Terraform state independently of the website hosting bucket, with versioning, encryption, and state locking.

### 3. Automated CI/CD Pipeline

GitHub Actions automates website deployment.

The deployment process:

1. Website changes are merged into the `main` branch.
2. GitHub Actions starts the deployment workflow.
3. GitHub authenticates to AWS using OIDC.
4. AWS IAM provides temporary credentials through a dedicated deployment role.
5. Website files are synchronized to the private S3 bucket.
6. CloudFront cache invalidation makes updated content available.

Infrastructure provisioning and website deployment are maintained as separate workflows.

## Security Implementation

Security is incorporated into the architecture through:

- Private S3 origin with CloudFront OAC.
