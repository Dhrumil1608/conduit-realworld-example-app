

# Private S3 bucket for the Conduit React frontend.
resource "aws_s3_bucket" "frontend" {
  bucket = "${var.common_name}-frontend-${var.account_id}"

  tags = merge(var.common_tags, {
    Name = "${var.common_name}-frontend"
  })
}

# Block all public access to the frontend bucket.
resource "aws_s3_bucket_public_access_block" "frontend" {
  bucket = aws_s3_bucket.frontend.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Enforce bucket-owner ownership for uploaded objects.
resource "aws_s3_bucket_ownership_controls" "frontend" {
  bucket = aws_s3_bucket.frontend.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

# Encrypt frontend objects at rest using S3-managed encryption.
resource "aws_s3_bucket_server_side_encryption_configuration" "frontend" {
  bucket = aws_s3_bucket.frontend.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}
