data "aws_elb_service_account" "this" {}

data "aws_caller_identity" "current" {}

resource "aws_s3_bucket" "this" {
  bucket = var.bucket_name

  tags = merge(local.common_tags, {
    Name = var.bucket_name
    Tier = "data"
  })
}

resource "aws_s3_bucket_public_access_block" "this" {
  bucket = aws_s3_bucket.this.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "this" {
  bucket = aws_s3_bucket.this.id

  versioning_configuration {
    status = var.enable_versioning ? "Enabled" : "Suspended"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  bucket = aws_s3_bucket.this.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = var.kms_key_arn
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "this" {
  bucket = aws_s3_bucket.this.id

  rule {
    id     = "transition-noncurrent"
    status = "Enabled"

    filter {}

    transition {
      days          = var.lifecycle_transition_days
      storage_class = "STANDARD_IA"
    }

    dynamic "noncurrent_version_expiration" {
      for_each = var.lifecycle_expiration_days > 0 ? [1] : []
      content {
        noncurrent_days = var.lifecycle_expiration_days
      }
    }
  }
}

resource "aws_s3_bucket_policy" "this" {
  bucket = aws_s3_bucket.this.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat(
      [
        {
          Sid       = "DenyInsecureTransport"
          Effect    = "Deny"
          Principal = "*"
          Action    = "s3:*"
          Resource = [
            aws_s3_bucket.this.arn,
            "${aws_s3_bucket.this.arn}/*",
          ]
          Condition = {
            Bool = {
              "aws:SecureTransport" = "false"
            }
          }
        },
        {
          Sid       = "DenyUnencryptedObjectUploads"
          Effect    = "Deny"
          Principal = "*"
          Action    = "s3:PutObject"
          Resource  = "${aws_s3_bucket.this.arn}/*"
          Condition = {
            StringNotEquals = {
              "s3:x-amz-server-side-encryption" = "aws:kms"
            }
          }
        },
      ],
      var.enable_alb_access_logs ? [
        {
          Sid    = "AllowELBAccessLogs"
          Effect = "Allow"
          Principal = {
            AWS = data.aws_elb_service_account.this.arn
          }
          Action   = "s3:PutObject"
          Resource = "${aws_s3_bucket.this.arn}/${var.alb_access_logs_prefix}/AWSLogs/${data.aws_caller_identity.current.account_id}/*"
        },
        {
          Sid    = "AllowELBAccessLogsAclCheck"
          Effect = "Allow"
          Principal = {
            AWS = data.aws_elb_service_account.this.arn
          }
          Action   = "s3:GetBucketAcl"
          Resource = aws_s3_bucket.this.arn
        },
      ] : []
    )
  })
}
