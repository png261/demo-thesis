variable "aws_region" {
  description = "AWS region where the image storage bucket will be created."
  type        = string
}

variable "environment" {
  description = "Deployment environment name used for tagging."
  type        = string
  default     = "dev"
}

variable "bucket_name" {
  description = "Globally unique S3 bucket name for website image assets. Must be provided to avoid deterministic names that can collide globally."
  type        = string

  validation {
    condition = (
      length(var.bucket_name) >= 3 &&
      length(var.bucket_name) <= 63 &&
      can(regex("^[a-z0-9][a-z0-9.-]*[a-z0-9]$", var.bucket_name)) &&
      !can(regex("[A-Z_]", var.bucket_name)) &&
      !can(regex("\\.\\.", var.bucket_name)) &&
      !can(regex("-\\.", var.bucket_name)) &&
      !can(regex("\\.-", var.bucket_name)) &&
      !can(regex("^[0-9]+\\.[0-9]+\\.[0-9]+\\.[0-9]+$", var.bucket_name)) &&
      !startswith(var.bucket_name, "xn--") &&
      !startswith(var.bucket_name, "sthree-") &&
      !endswith(var.bucket_name, "-s3alias") &&
      !endswith(var.bucket_name, "--ol-s3") &&
      !endswith(var.bucket_name, ".mrap") &&
      !endswith(var.bucket_name, "--x-s3") &&
      !endswith(var.bucket_name, "--table-s3")
    )
    error_message = "bucket_name must be a valid globally unique S3 bucket name: 3-63 characters, lowercase letters/numbers/dots/hyphens only, begin and end with a letter or number, no adjacent dots or dot-hyphen pairs, not formatted as an IP address, and not using reserved S3 prefixes/suffixes."
  }
}

variable "project_name" {
  description = "Short project name used for tagging or external naming conventions. It is not used to generate the bucket name."
  type        = string
  default     = "website-images"
}

variable "allowed_cors_origins" {
  description = "Website origins allowed to read image assets from the bucket. Use HTTPS origins for deployed websites; localhost HTTP origins are allowed for local development. Empty list disables CORS configuration."
  type        = list(string)
  default     = []

  validation {
    condition = alltrue([
      for origin in var.allowed_cors_origins :
      can(regex("^https://[^[:space:]/$.?#][^[:space:]]*$", origin)) ||
      can(regex("^http://localhost(:[0-9]{1,5})?$", origin)) ||
      can(regex("^http://127\\.0\\.0\\.1(:[0-9]{1,5})?$", origin))
    ])
    error_message = "allowed_cors_origins must contain HTTPS website origins, or HTTP localhost/127.0.0.1 origins for documented local development only. Do not use '*' for website image access."
  }
}

variable "cors_allowed_methods" {
  description = "HTTP methods allowed by the S3 CORS rule. Website image reads should normally use GET and HEAD only."
  type        = list(string)
  default     = ["GET", "HEAD"]

  validation {
    condition = (
      length(var.cors_allowed_methods) > 0 &&
      alltrue([
        for method in var.cors_allowed_methods : contains(["GET", "HEAD"], method)
      ])
    )
    error_message = "cors_allowed_methods must contain only GET and/or HEAD for website image delivery."
  }
}

variable "cors_max_age_seconds" {
  description = "Browser cache duration, in seconds, for S3 CORS preflight responses."
  type        = number
  default     = 3000
}

variable "tags" {
  description = "Additional tags to apply to created resources."
  type        = map(string)
  default     = {}
}
