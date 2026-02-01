resource "aws_apigatewayv2_api" "this" {
  name          = "${var.project_name}-api"
  protocol_type = "HTTP"

  cors_configuration {
    allow_origins = ["https://${var.cloudfront_domain}"]
    allow_methods = ["GET", "POST", "PUT", "DELETE", "OPTIONS"]
    allow_headers = ["Authorization", "Content-Type"]
  }
}

resource "aws_apigatewayv2_authorizer" "cognito" {
  api_id           = aws_apigatewayv2_api.this.id
  name             = "cognito-authorizer"
  authorizer_type  = "JWT"
  identity_sources = ["$request.header.Authorization"]

  jwt_configuration {
    audience = [var.user_pool_client_id]
    issuer   = "https://cognito-idp.${var.region}.amazonaws.com/${var.user_pool_id}"
  }
}

locals {
  todo_routes = {
    post = {
      method = "POST"
      path   = "/todos"
      lambda = var.todo_post_lambda_arn
    }
    get = {
      method = "GET"
      path   = "/todos"
      lambda = var.todo_get_lambda_arn
    }
    put = {
      method = "PUT"
      path   = "/todos/{id}"
      lambda = var.todo_put_lambda_arn
    }
    delete = {
      method = "DELETE"
      path   = "/todos/{id}"
      lambda = var.todo_delete_lambda_arn
    }
  }
}

resource "aws_apigatewayv2_integration" "todo" {
  for_each = local.todo_routes

  api_id                 = aws_apigatewayv2_api.this.id
  integration_type       = "AWS_PROXY"
  integration_uri        = each.value.lambda
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_route" "todo" {
  for_each = local.todo_routes

  api_id             = aws_apigatewayv2_api.this.id
  route_key          = "${each.value.method} ${each.value.path}"
  target             = "integrations/${aws_apigatewayv2_integration.todo[each.key].id}"
  authorizer_id      = aws_apigatewayv2_authorizer.cognito.id
  authorization_type = "JWT"
}

resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.this.id
  name        = "$default"
  auto_deploy = true
}
