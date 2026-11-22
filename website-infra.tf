# 1. Website Hosting S3 Bucket
resource "aws_s3_bucket" "site_bucket" {
  bucket = "nitesh-devops-static-site-2026" # Unique bucket name
}

resource "aws_s3_bucket_public_access_block" "site_public_access" {
  bucket                  = aws_s3_bucket.site_bucket.id
  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

resource "aws_s3_bucket_website_configuration" "site_config" {
  bucket = aws_s3_bucket.site_bucket.id

  index_document {
    suffix = "index.html"
  }
}

resource "aws_s3_bucket_policy" "public_read" {
  depends_on = [aws_s3_bucket_public_access_block.site_public_access]
  bucket     = aws_s3_bucket.site_bucket.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "PublicReadGetObject"
      Effect    = "Allow"
      Principal = "*"
      Action    = "s3:GetObject"
      Resource  = "${aws_s3_bucket.site_bucket.arn}/*"
    }]
  })
}

# 2. CloudFront CDN Distribution
resource "aws_cloudfront_distribution" "site_cdn" {
  enabled             = true
  default_root_object = "index.html"

  origin {
    domain_name = aws_s3_bucket_website_configuration.site_config.website_endpoint
    origin_id   = "S3-Website-Origin"

    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "http-only"
      origin_ssl_protocols   = ["TLSv1.2"]
    }
  }

  default_cache_behavior {
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    target_origin_id       = "S3-Website-Origin"
    viewer_protocol_policy = "redirect-to-https"

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }
}

# 3. Outputs (Deployment Workflow inhe dynamically padhega)
output "website_bucket_name" {
  value = aws_s3_bucket.site_bucket.id
}

output "cloudfront_distribution_id" {
  value = aws_cloudfront_distribution.site_cdn.id
}

output "live_website_url" {
  value = "https://${aws_cloudfront_distribution.site_cdn.domain_name}"
}
