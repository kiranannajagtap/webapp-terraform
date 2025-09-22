resource "aws_s3_bucket" "my_bucket" {
  bucket = "bucket-to-store-appspec"

  tags = {
    Name = "bucket-to-store-appspec"
  }
}

# Use aws_s3_bucket_public_access_block to block public access (recommended)
resource "aws_s3_bucket_public_access_block" "block_public_access" {
  bucket = aws_s3_bucket.my_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
