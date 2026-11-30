# KMS Key for Application Media Storage
resource "aws_kms_key" "storage" {
  description             = "KMS Key for ShopNest Application S3 Storage - ${var.environment}"
  deletion_window_in_days = 30
  enable_key_rotation     = true

  tags = {
    Name        = "shopnest-storage-key-${var.environment}"
    Environment = var.environment
  }
}

resource "aws_kms_alias" "storage" {
  name          = "alias/shopnest-storage-${var.environment}"
  target_key_id = aws_kms_key.storage.key_id
}

# S3 Application Media & Asset Storage Bucket
resource "aws_s3_bucket" "app_storage" {
  bucket_prefix = "${var.bucket_prefix}-${var.environment}-"
  force_destroy = var.environment == "dev"

  tags = {
    Name        = "shopnest-media-${var.environment}"
    Environment = var.environment
  }
}

# Bucket Versioning
resource "aws_s3_bucket_versioning" "storage_versioning" {
  bucket = aws_s3_bucket.app_storage.id
  versioning_configuration {
    status = "Enabled"
  }
}

# Enforce Server-Side KMS Encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "storage_encryption" {
  bucket = aws_s3_bucket.app_storage.id

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = aws_kms_key.storage.arn
      sse_algorithm     = "aws:kms"
    }
    bucket_key_enabled = true
  }
}

# Public Access Block
resource "aws_s3_bucket_public_access_block" "storage_pab" {
  bucket = aws_s3_bucket.app_storage.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Lifecycle Management: Transition older versions to Standard-IA
resource "aws_s3_bucket_lifecycle_configuration" "storage_lifecycle" {
  bucket = aws_s3_bucket.app_storage.id

  rule {
    id     = "archive-infrequent"
    status = "Enabled"

    filter {}

    transition {
      days          = 30
      storage_class = "STANDARD_IA"
    }

    noncurrent_version_transition {
      noncurrent_days = 30
      storage_class   = "STANDARD_IA"
    }

    noncurrent_version_expiration {
      noncurrent_days = 90
    }
  }
}

# CORS Configuration for Frontend Direct Uploads / Image Displays
resource "aws_s3_bucket_cors_configuration" "storage_cors" {
  bucket = aws_s3_bucket.app_storage.id

  cors_rule {
    allowed_headers = ["*"]
    allowed_methods = ["GET", "HEAD"]
    allowed_origins = ["*"]
    expose_headers  = ["ETag"]
    max_age_seconds = 3000
  }
}
