locals {
  bucket_name = var.bucket_name
}

module "website_image_bucket" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "4.6.0"

  bucket = local.bucket_name

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true

  control_object_ownership = true
  object_ownership         = "BucketOwnerEnforced"
  acl                      = null

  versioning = {
    enabled = true
  }

  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
    }
  }

  cors_rule = length(var.allowed_cors_origins) > 0 ? [
    {
      allowed_methods = var.cors_allowed_methods
      allowed_origins = var.allowed_cors_origins
      allowed_headers = ["*"]
      expose_headers  = ["ETag"]
      max_age_seconds = var.cors_max_age_seconds
    }
  ] : []

  tags = merge(var.tags, {
    Name        = local.bucket_name
    Project     = var.project_name
    Environment = var.environment
    Purpose     = "website-image-storage"
    ManagedBy   = "ManualConsoleDrift"
    ThesisScope = "manual-drift-created-after-deploy"
  })
}
