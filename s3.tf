## Sufixo aleatorio para garantir nome de bucket unico globalmente ##
resource "random_id" "suffix" {
  byte_length = 4
}

## Bucket S3 que recebe os VPC Flow Logs ##
resource "aws_s3_bucket" "logs" {
  bucket        = "${var.vpc_name}-vpc-logs-${random_id.suffix.hex}"
  force_destroy = true

  tags = {
    Name = "${var.vpc_name}-vpc-logs"
  }
}

## Bloqueia todo acesso publico ao bucket ##
resource "aws_s3_bucket_public_access_block" "logs" {
  bucket                  = aws_s3_bucket.logs.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

## Criptografia padrao (SSE-S3) ##
resource "aws_s3_bucket_server_side_encryption_configuration" "logs" {
  bucket = aws_s3_bucket.logs.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

## Versionamento habilitado ##
resource "aws_s3_bucket_versioning" "logs" {
  bucket = aws_s3_bucket.logs.id

  versioning_configuration {
    status = "Enabled"
  }
}
