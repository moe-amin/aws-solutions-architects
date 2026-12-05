# AWS Portfolio Platform — Architecture Overview

![AWS Portfolio Platform Architecture](./aws-architecture-diagram.png)

## 1. Introduction

The AWS Portfolio Platform is a production-deployed static website infrastructure designed to demonstrate secure cloud architecture, Infrastructure as Code (IaC), and automated deployment practices.

The platform uses Amazon Web Services (AWS) for content delivery and hosting, Terraform for infrastructure provisioning, and GitHub Actions for continuous integration and continuous deployment (CI/CD).

The architecture emphasizes security, automation, maintainability, and cost-conscious resource selection.

## 2. Architecture Objectives

The primary objectives are:

- Deliver the portfolio website through a globally distributed content delivery network.
- Keep the Amazon S3 origin private and prevent direct public access.
- Enforce HTTPS for website visitors.
- Provision and manage infrastructure using reusable Terraform modules.
- Automate website deployment through GitHub Actions.
- Authenticate GitHub Actions to AWS using OpenID Connect (OIDC), without storing long-lived AWS access keys in GitHub.
- Maintain Terraform state remotely using Amazon S3 with versioning and state locking.

## 3. Application Delivery Architecture

### 3.1 DNS — Amazon Route 53

Amazon Route 53 manages the domain's DNS records.

Alias records direct the root domain and the `www` subdomain to the CloudFront distribution.

### 3.2 Content Delivery — Amazon CloudFront

Amazon CloudFront provides the global content delivery layer.

The distribution is configured with:

- HTTPS redirection.
- Custom domain aliases.
- ACM-managed TLS certificate.
- Private Amazon S3 origin.
- Origin Access Control (OAC).
- Caching and compression.
- Security response headers.
- Custom error-page handling.

### 3.3 TLS Certificate — AWS Certificate Manager

AWS Certificate Manager (ACM) manages the TLS certificate for the custom domain and its `www` subdomain.

The certificate is provisioned in `us-east-1`, as required for CloudFront distributions.

### 3.4 Private Storage — Amazon S3

Amazon S3 stores the static website content, including HTML pages, stylesheets, JavaScript, and website assets.

The bucket is configured with:

- S3 Block Public Access.
- Bucket-owner-enforced object ownership.
- Server-side encryption.
- Versioning.
- A bucket policy that grants the CloudFront OAC the required access.

Visitors access the content through CloudFront rather than directly accessing the S3 bucket.

## 4. CI/CD Architecture

GitHub Actions automates the deployment of website changes to AWS.

The deployment workflow follows this sequence:

1. A website change is merged into the `main` branch.
2. GitHub Actions starts the deployment workflow.
3. The workflow authenticates to AWS using GitHub OIDC.
4. AWS STS provides temporary credentials through the dedicated IAM deployment role.
5. The workflow synchronizes website files with the private S3 bucket.
6. CloudFront cache invalidation is requested to make updated content available.

The deployment uses AWS CLI commands to synchronize website content and invalidate the CloudFront cache.

The workflow does not provision or modify Terraform-managed infrastructure.

## 5. Identity and Access Management

GitHub Actions uses OpenID Connect federation to assume a dedicated AWS IAM deployment role.

The trust policy restricts access to the intended GitHub repository and `main` branch.

The deployment role follows least-privilege principles and grants only the permissions required for website deployment, including:

- Listing the designated S3 bucket.
- Uploading and deleting website objects.
- Aborting incomplete multipart uploads.
- Creating CloudFront invalidations for the designated distribution.

No long-lived AWS access keys are stored in GitHub repository secrets.

## 6. Infrastructure as Code — Terraform

Terraform provisions and manages the AWS infrastructure through reusable modules.

The project separates infrastructure configuration into logical components, including:

- Amazon S3.
- Amazon CloudFront.
- AWS Certificate Manager.
- Amazon Route 53.
- IAM and GitHub OIDC.
- Monitoring-related infrastructure modules, where applicable.

Environment-specific configuration is maintained separately from reusable module definitions.

### 6.1 Remote Terraform State

Terraform state is stored in a dedicated Amazon S3 backend bucket, separate from the website hosting bucket.

The backend uses:

- S3 versioning.
- Server-side encryption.
- Terraform S3-native state locking through `use_lockfile`.

This provides centralized state storage and helps prevent concurrent state modifications.

## 7. Security Architecture

The platform implements several security controls:

| Area                 | Implemented control                    |
| -------------------- | -------------------------------------- |
| Website access       | HTTPS enforcement                      |
| TLS                  | ACM certificate                        |
| Content delivery     | CloudFront                             |
| Origin protection    | Private S3 and OAC                     |
| S3 exposure          | Block Public Access                    |
| Storage              | Server-side encryption and versioning  |
| Deployment identity  | GitHub OIDC federation                 |
| AWS permissions      | Dedicated least-privilege IAM role     |
| Infrastructure state | Encrypted S3 backend and state locking |
| HTTP security        | CloudFront response security headers   |

## 8. Operational Considerations

- Website content is deployed independently of infrastructure changes.
- Terraform is used to manage infrastructure configuration.
- CloudFront invalidation follows website deployment.
- Terraform state backups and versioning support recovery.
- Infrastructure changes are reviewed through Terraform plans before application.

## 9. Design Decisions

The platform uses a private S3 origin rather than public S3 website hosting. This allows CloudFront to control access to stored website content through OAC.

GitHub OIDC was selected instead of long-lived AWS access keys to reduce credential-management risk.

Terraform modules provide separation of concerns and make infrastructure components easier to maintain and reuse.

A dedicated state bucket separates Terraform state management from application content storage.

## 10. Conclusion

The AWS Portfolio Platform demonstrates an integrated approach to cloud infrastructure engineering by combining secure content delivery, Infrastructure as Code, identity federation, and automated deployment.

The architecture provides a maintainable foundation for a professional static website while demonstrating practical AWS and DevOps engineering capabilities.
