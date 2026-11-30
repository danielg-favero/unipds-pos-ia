terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-west-2"
}

resource "aws_s3_bucket" "nexus_apollo_data" {
  bucket = "nexus-apollo-data"
  acl    = "private"

  versioning {
    enabled = true
  }

  server_side_encryption_configuration {
    rule {
      apply_server_side_encryption_by_default {
        sse_algorithm = "AES256"
      }
    }
  }

  lifecycle_rule {
    id      = "log"
    enabled = true

    transition {
      days          = 30
      storage_class = "STANDARD_IA"
    }

    expiration {
      days = 365
    }
  }

  tags = {
    Environment = "Production"
    Terraform   = "true"
  }
}

resource "aws_s3_bucket_public_access_block" "nexus_apollo_data" {
  bucket = aws_s3_bucket.nexus_apollo_data.id

  block_public_acls   = true
  block_public_policy = true
  ignore_public_acls  = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_policy" "nexus_apollo_data" {
  bucket = aws_s3_bucket.nexus_apollo_data.id

  policy = data.aws_iam_policy_document.nexus_apollo_data.json
}

data "aws_iam_policy_document" "nexus_apollo_data" {
  statement {
    sid = "AllowReadWrite"

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
    }

    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
      "s3:ListBucket"
    ]

    resources = [
      aws_s3_bucket.nexus_apollo_data.arn,
      "${aws_s3_bucket.nexus_apollo_data.arn}/*"
    ]
  }
}

data "aws_caller_identity" "current" {}