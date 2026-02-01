resource "aws_ssm_parameter" "frontend_bucket" {
  name  = "/${var.project_name}/frontend_bucket"
  type  = "String"
  value = aws_s3_bucket.frontend.bucket
}

resource "aws_ssm_parameter" "cloudfront_id" {
  name  = "/${var.project_name}/cloudfront_id"
  type  = "String"
  value = aws_cloudfront_distribution.frontend.id
}