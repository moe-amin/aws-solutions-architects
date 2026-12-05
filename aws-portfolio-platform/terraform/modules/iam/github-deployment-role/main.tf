
# Build the trust policy that determines which GitHub Actions
# identity is allowed to assume this IAM role.
data "aws_iam_policy_document" "trust" {
  statement {
    sid     = "AllowGitHubActionsOIDC"
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    # Trust only the GitHub OIDC provider registered in this AWS account.
    principals {
      type        = "Federated"
      identifiers = [var.oidc_provider_arn]
    }

    # Accept only tokens intended for AWS Security Token Service.
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    # Restrict authentication to the specified repository and branch.
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values = [
        "repo:${var.github_owner}/${var.github_repository}:ref:refs/heads/${var.github_branch}"
      ]
    }
  }
}

# Create the IAM role that GitHub Actions will temporarily assume.
resource "aws_iam_role" "this" {
  name                 = var.role_name
  assume_role_policy   = data.aws_iam_policy_document.trust.json
  max_session_duration = var.max_session_duration

  tags = var.tags
}

# Define the permissions required to deploy the static website.
data "aws_iam_policy_document" "deployment" {

  # Bucket-level permissions: list objects so the deployment process
  # can compare the local website with the existing S3 bucket.
  statement {
    sid    = "ListWebsiteBucket"
    effect = "Allow"

    actions = [
      "s3:ListBucket"
    ]

    resources = [var.s3_bucket_arn]
  }

  # Object-level permissions: upload new files, remove obsolete files,
  # and clean up failed multipart uploads.
  statement {
    sid    = "ManageWebsiteObjects"
    effect = "Allow"

    actions = [
      "s3:AbortMultipartUpload",
      "s3:DeleteObject",
      "s3:PutObject"
    ]

    resources = ["${var.s3_bucket_arn}/*"]
  }

  # Allow cache invalidation only on our designated CloudFront distribution.
  statement {
    sid    = "InvalidateCloudFrontCache"
    effect = "Allow"

    actions = [
      "cloudfront:CreateInvalidation"
    ]

    resources = [var.cloudfront_distribution_arn]
  }
}

# Attach the deployment permissions policy to the IAM role.
resource "aws_iam_role_policy" "deployment" {
  name   = "${var.role_name}-policy"
  role   = aws_iam_role.this.id
  policy = data.aws_iam_policy_document.deployment.json
}
