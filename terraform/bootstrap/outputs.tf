output "state_bucket_id" {
  description = "The ID and name of the S3 state storage bucket"
  value       = aws_s3_bucket.state_bucket.id
}

output "state_bucket_arn" {
  description = "The ARN of the S3 state storage bucket"
  value       = aws_s3_bucket.state_bucket.arn
}

output "kms_key_arn" {
  description = "The ARN of the KMS key used for encrypting the Terraform state bucket"
  value       = aws_kms_key.state_key.arn
}

output "backend_config_template" {
  description = "Example backend configuration snippet for environment main.tf"
  value       = <<-EOT
    terraform {
      backend "s3" {
        bucket       = "${aws_s3_bucket.state_bucket.id}"
        key          = "environments/dev/terraform.tfstate"
        region       = "${var.aws_region}"
        encrypt      = true
        use_lockfile = true
      }
    }
  EOT
}
