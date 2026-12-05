# ---------------------------------------------------------
# 1. CloudFront Origin Access Control (OAC)
# ---------------------------------------------------------
# OAC allows CloudFront to securely access our private S3
# bucket without making the bucket publicly accessible.
#
# signing_behavior = "always" ensures CloudFront signs
# every origin request using AWS Signature Version 4.
# ---------------------------------------------------------

resource "aws_cloudfront_origin_access_control" "this" {
  name                              = "${var.origin_bucket_id}-oac"
  description                       = "OAC for the portfolio website S3 origin"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# ---------------------------------------------------------
# 1. CloudFront Response Headers Policy
# ---------------------------------------------------------
# Centralizes browser security headers for our website.
# CloudFront adds these headers to responses delivered
# to website visitors.
# ---------------------------------------------------------

resource "aws_cloudfront_response_headers_policy" "security" {
  name    = "${var.origin_bucket_id}-security-headers"
  comment = "Security headers for the AWS portfolio website"

  security_headers_config {

    # -----------------------------------------------------
    # Prevent MIME-type sniffing.
    # The browser must respect the Content-Type provided.
    # -----------------------------------------------------

    content_type_options {
      override = true
    }

    # -----------------------------------------------------
    # Prevent the website from being embedded in frames.
    # Helps protect against clickjacking attacks.
    # -----------------------------------------------------

    frame_options {
      frame_option = "DENY"
      override     = true
    }

    # -----------------------------------------------------
    # Control referral information sent to other websites.
    # Preserve the full URL for same-origin requests, but
    # send only the origin for cross-origin HTTPS requests.
    # -----------------------------------------------------

    referrer_policy {
      referrer_policy = "strict-origin-when-cross-origin"
      override        = true
    }

    # -----------------------------------------------------
    # HTTP Strict Transport Security (HSTS).
    # Instructs browsers to use HTTPS for one year.
    # include_subdomains applies this rule to subdomains.
    # preload is disabled until we deliberately assess it.
    # -----------------------------------------------------

    strict_transport_security {
      access_control_max_age_sec = 31536000
      include_subdomains         = true
      preload                    = false
      override                   = true
    }
  }
}

# ---------------------------------------------------------
# 3. CloudFront Distribution
# ---------------------------------------------------------
# Creates the global CDN distribution responsible for
# delivering our static website through AWS edge locations.
# ---------------------------------------------------------

resource "aws_cloudfront_distribution" "this" {
  # Enable the distribution and IPv6 support.
  enabled         = true
  is_ipv6_enabled = true

  # Website configuration.
  comment             = "AWS Portfolio Platform"
  default_root_object = "index.html"

  # Control the geographical coverage and associated cost.
  price_class = var.price_class

  # Associate our custom domains with this distribution.
  aliases = var.domain_names

  # -------------------------------------------------------
  # 2.1 S3 Origin Configuration
  # -------------------------------------------------------
  # CloudFront connects to the S3 REST API endpoint.
  # OAC secures this connection.
  # -------------------------------------------------------

  origin {
    domain_name              = var.origin_bucket_domain_name
    origin_id                = "portfolio-s3-origin"
    origin_access_control_id = aws_cloudfront_origin_access_control.this.id
  }

  # -------------------------------------------------------
  # Default Cache Behavior — HTML and Website Pages
  # -------------------------------------------------------
  # Handles requests that do not match a more specific
  # ordered cache behavior, including the website homepage.
  # Uses the short-duration HTML cache policy.
  # -------------------------------------------------------

  default_cache_behavior {
    target_origin_id       = "portfolio-s3-origin"
    viewer_protocol_policy = "redirect-to-https"

    allowed_methods = ["GET", "HEAD"]
    cached_methods  = ["GET", "HEAD"]

    compress        = true
    cache_policy_id = aws_cloudfront_cache_policy.html.id

    # Apply browser security headers to responses.
  response_headers_policy_id = aws_cloudfront_response_headers_policy.security.id
  }

  # -------------------------------------------------------
  # Ordered Cache Behavior — Static Website Assets
  # -------------------------------------------------------
  # Requests matching /assets/* use the longer caching policy.
  # This covers CSS, JavaScript, images and fonts stored
  # under the website/assets directory.
  # -------------------------------------------------------
ordered_cache_behavior {
  path_pattern           = "/assets/*"
  target_origin_id       = "portfolio-s3-origin"
  viewer_protocol_policy = "redirect-to-https"

  allowed_methods = ["GET", "HEAD"]
  cached_methods  = ["GET", "HEAD"]

  compress        = true
  cache_policy_id = aws_cloudfront_cache_policy.assets.id

  # Apply the same security headers to static assets.
  response_headers_policy_id = aws_cloudfront_response_headers_policy.security.id
}


# Serve a custom page for genuine 404 errors while preserving
# the HTTP 404 status for browsers and search engines.
# 2.2 Custom Error Responses
  # -------------------------------------------------------

  # Handle missing objects when S3 returns AccessDenied (403).
  # This can happen with private S3 origins when the caller
  # does not have permission to list the bucket.
  # Return our custom 404 page with the correct HTTP status.
  custom_error_response {
    error_code            = 403
    response_code         = 404
    response_page_path    = "/404.html"
    error_caching_min_ttl = 60
  }

  # Handle genuine HTTP 404 responses from the origin.
  custom_error_response {
    error_code            = 404
    response_code         = 404
    response_page_path    = "/404.html"
    error_caching_min_ttl = 60
  }
  # -------------------------------------------------------
  # 2.3 Viewer Certificate
  # -------------------------------------------------------
  # Attach our ACM certificate issued in us-east-1.
  # Enforce TLS 1.2 or later for HTTPS connections.
  # -------------------------------------------------------

  viewer_certificate {
    acm_certificate_arn      = var.acm_certificate_arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }

  # -------------------------------------------------------
  # 2.4 Geographic Restrictions
  # -------------------------------------------------------
  # Allow visitors from all geographical locations.
  # -------------------------------------------------------

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  # Apply project ownership and management tags.
  tags = merge(var.tags, {
    Name      = "aws-portfolio-platform"
    ManagedBy = "Terraform"
  })
}


# ---------------------------------------------------------
#4. HTML Cache Policy
# ---------------------------------------------------------
# HTML pages receive a short cache duration so that website
# content and page updates become visible relatively quickly.
#
# Default TTL: 60 seconds
# Maximum TTL: 5 minutes
# Minimum TTL: 0 seconds
# ---------------------------------------------------------

resource "aws_cloudfront_cache_policy" "html" {
  name        = "${var.origin_bucket_id}-html-cache"
  comment     = "Short caching policy for portfolio HTML pages"
  min_ttl     = 0
  default_ttl = 60
  max_ttl     = 300

  parameters_in_cache_key_and_forwarded_to_origin {
    # Do not include cookies in the cache key.
    cookies_config {
      cookie_behavior = "none"
    }

    # Do not forward unnecessary request headers.
    headers_config {
      header_behavior = "none"
    }

    # Do not vary cached HTML by query string.
    query_strings_config {
      query_string_behavior = "none"
    }

    # Enable compression support.
    enable_accept_encoding_gzip   = true
    enable_accept_encoding_brotli = true
  }
}


# ---------------------------------------------------------
# 5. Static Assets Cache Policy
# ---------------------------------------------------------
# CSS, JavaScript, images and fonts are cached for longer
# because these resources usually change less frequently.
#
# Default TTL: 1 day
# Maximum TTL: 1 year
# Minimum TTL: 1 second
# ---------------------------------------------------------

resource "aws_cloudfront_cache_policy" "assets" {
  name        = "${var.origin_bucket_id}-assets-cache"
  comment     = "Long caching policy for portfolio static assets"
  min_ttl     = 1
  default_ttl = 86400
  max_ttl     = 31536000

  parameters_in_cache_key_and_forwarded_to_origin {
    cookies_config {
      cookie_behavior = "none"
    }

    headers_config {
      header_behavior = "none"
    }

    query_strings_config {
      query_string_behavior = "none"
    }

    enable_accept_encoding_gzip   = true
    enable_accept_encoding_brotli = true
  }
}