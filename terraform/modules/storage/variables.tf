variable "environment" {
  description = "Target environment name (dev, staging, prod)"
  type        = string
}

variable "bucket_prefix" {
  description = "Prefix for the application media S3 bucket"
  type        = string
  default     = "shopnest-media-assets"
}
