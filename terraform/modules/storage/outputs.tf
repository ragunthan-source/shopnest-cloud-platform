output "bucket_id" {
  description = "The name of the application storage bucket"
  value       = aws_s3_bucket.app_storage.id
}

output "bucket_arn" {
  description = "The ARN of the application storage bucket"
  value       = aws_s3_bucket.app_storage.arn
}

output "bucket_domain_name" {
  description = "The bucket domain name"
  value       = aws_s3_bucket.app_storage.bucket_domain_name
}
