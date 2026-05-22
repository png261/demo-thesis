# demo-thesis

## Website image storage Terraform/OpenTofu template

This repository contains a reusable AWS S3 bucket template for storing image assets used by a website.

Secure defaults included:

- S3 bucket public access is blocked.
- Server-side encryption is enabled with Amazon S3 managed keys (`AES256`).
- Bucket versioning is enabled.
- Object ownership is enforced by the bucket owner.
- CORS is configurable and disabled by default.
- Region, environment, bucket name, allowed website origins, and tags are configurable variables.
- The S3 bucket name is required instead of generated deterministically, avoiding reusable template defaults that collide in S3's global bucket namespace.

> Because public access is blocked, serve images through a controlled delivery layer such as Amazon CloudFront with Origin Access Control, or generate signed URLs from your application, rather than making the bucket public.

### Files

- `versions.tf` configures Terraform/OpenTofu and the AWS provider.
- `main.tf` creates the image asset bucket using the pinned `terraform-aws-modules/s3-bucket/aws` module.
- `variables.tf` defines configurable inputs and validation rules.
- `outputs.tf` exposes bucket identifiers and domain information.

### Naming and state notes

S3 bucket names are globally unique across AWS accounts and regions. This template requires `bucket_name` so each deployment chooses an explicit, reviewed name instead of relying on a deterministic default such as `<project>-<environment>-assets`, which can easily collide when reused.

If you prefer automated naming, generate the unique suffix outside this template or intentionally add a Terraform-managed random resource in your own wrapper. Terraform-managed random suffixes are stored in state and remain stable until their resource is removed, replaced, or state is recreated; changing the resulting bucket name forces replacement of the S3 bucket and requires a data migration plan.

### CORS defaults and validation

CORS is disabled by default (`allowed_cors_origins = []`). For deployed websites, provide only explicit `https://` origins. HTTP origins are accepted only for local development with `localhost` or `127.0.0.1` and optional ports. Wildcard origins (`*`) are intentionally rejected.

Allowed CORS methods are restricted to `GET` and `HEAD`, which are sufficient for website image display. Do not broaden methods unless you are intentionally supporting browser uploads and have reviewed the additional security controls needed for that workflow.

### Example usage

Create a `terraform.tfvars` file locally, or pass variables through your CI/CD system:

```hcl
aws_region  = "us-east-1"
environment = "dev"
project_name = "my-website"

# Required. Must be globally unique across all S3 buckets.
bucket_name = "my-website-dev-images-123456"

allowed_cors_origins = [
  "https://www.example.com",
  "https://example.com"
]

# Optional; defaults to ["GET", "HEAD"].
cors_allowed_methods = ["GET", "HEAD"]

tags = {
  Project = "my-website"
  Owner   = "web-team"
}
```

For local development CORS testing only, you may use localhost origins:

```hcl
allowed_cors_origins = [
  "http://localhost:3000",
  "http://127.0.0.1:5173"
]
```

### Validate without deploying

Run one of the following from the repository root:

```bash
terraform init
terraform validate
```

or, with OpenTofu:

```bash
tofu init
tofu validate
```

Do not apply directly to production without reviewing a plan and getting the appropriate approval.
