
# Expose the role ARN so the production configuration and
# GitHub Actions workflow can reference the deployment role.
output "role_arn" {
  description = "ARN of the GitHub Actions deployment role."
  value       = aws_iam_role.this.arn
}

# Expose the role name for operational identification.
output "role_name" {
  description = "Name of the GitHub Actions deployment role."
  value       = aws_iam_role.this.name
}
