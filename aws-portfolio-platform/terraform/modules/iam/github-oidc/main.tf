
data "tls_certificate" "github" {
  url = var.url
}

resource "aws_iam_openid_connect_provider" "github" {
  url             = var.url
  client_id_list  = var.client_id_list
  thumbprint_list = [data.tls_certificate.github.certificates[0].sha1_fingerprint]

  tags = var.tags
}
