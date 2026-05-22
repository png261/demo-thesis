output "image_bucket_name" {
  description = "Name of the S3 bucket for website image assets."
  value       = module.website_image_bucket.s3_bucket_id
}

output "image_bucket_arn" {
  description = "ARN of the S3 bucket for website image assets."
  value       = module.website_image_bucket.s3_bucket_arn
}

output "image_bucket_region" {
  description = "AWS region where the image bucket is created."
  value       = var.aws_region
}

output "image_bucket_domain_name" {
  description = "Regional domain name for the S3 bucket. Use behind CloudFront or another controlled delivery layer for public website access."
  value       = module.website_image_bucket.s3_bucket_bucket_regional_domain_name
}
