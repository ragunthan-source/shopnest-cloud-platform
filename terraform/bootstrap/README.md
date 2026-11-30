# Terraform State Bootstrap

This module provisions the foundational AWS infrastructure required to store and lock remote Terraform state files for the ShopNest platform.

## Why Bootstrap First?

Before Terraform can use remote state storage (S3 backend), the S3 bucket itself must exist. This bootstrap module is applied once using local state to create:

1. **S3 Bucket**: Versioned, non-public, TLS-enforced bucket for state objects.
2. **KMS Customer Managed Key**: Automatically rotates encryption keys for state data.
3. **S3 Native State Locking**: Uses Terraform 1.10+ native lockfiles (`use_lockfile = true`), eliminating the need for a separate Amazon DynamoDB table.

## Deployment Sequence (Manual Execution Only)

> **IMPORTANT**: The following commands illustrate how this is initialized in a real deployment. Do not run provisioning commands unless you are manually deploying to your personal AWS sandbox.

```bash
cd terraform/bootstrap
terraform init
terraform plan -out=bootstrap.tfplan
# terraform apply bootstrap.tfplan
```

Once provisioned, note the `state_bucket_id` output and configure `backend "s3"` in `terraform/environments/dev/backend.tf` and `terraform/environments/prod/backend.tf`.
