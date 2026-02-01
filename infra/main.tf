module "cognito" {
  source       = "./modules/cognito"
  project_name = var.project_name
}

module "dynamodb" {
  source       = "./modules/dynamodb"
  project_name = var.project_name
}

module "apigw" {
  source                 = "./modules/apigw"
  project_name           = var.project_name
  cloudfront_domain      = module.frontend.cloudfront_domain
  todo_post_lambda_arn   = module.todo_post_lambda.lambda_arn
  todo_get_lambda_arn    = module.todo_get_lambda.lambda_arn
  todo_put_lambda_arn    = module.todo_put_lambda.lambda_arn
  todo_delete_lambda_arn = module.todo_delete_lambda.lambda_arn
  user_pool_id           = module.cognito.user_pool_id
  user_pool_client_id    = module.cognito.user_pool_client_id
  region                 = var.region
}

resource "aws_s3_object" "frontend_config" {
  bucket = module.frontend.bucket
  key    = "config.json"

  content = jsonencode({
    cognito_client_id = module.cognito.user_pool_client_id
    api_url           = module.apigw.api_endpoint
  })

  content_type = "application/json"
}

module "frontend" {
  source       = "./modules/s3_frontend"
  project_name = var.project_name
}

module "lambda_role" {
  source       = "./modules/lambda_role"
  project_name = var.project_name
  dynamodb_arn = module.dynamodb.dynamodb_arn
}

module "todo_post_lambda" {
  source              = "./modules/lambda_function"
  project_name        = var.project_name
  lambda_suffix       = "post"
  handler             = "index.handler"
  runtime             = "python3.12"
  filename            = "${path.module}/../app/backend/lambda/todos/post/lambda.zip"
  lambda_role_arn     = module.lambda_role.lambda_role_arn
  apigw_arn           = module.apigw.apigw_arn
  dynamodb_table_name = module.dynamodb.dynamodb_arn
}

module "todo_get_lambda" {
  source              = "./modules/lambda_function"
  project_name        = var.project_name
  lambda_suffix       = "get"
  handler             = "index.handler"
  runtime             = "python3.12"
  filename            = "${path.module}/../app/backend/lambda/todos/get/lambda.zip"
  lambda_role_arn     = module.lambda_role.lambda_role_arn
  apigw_arn           = module.apigw.apigw_arn
  dynamodb_table_name = module.dynamodb.dynamodb_arn
}

module "todo_put_lambda" {
  source              = "./modules/lambda_function"
  project_name        = var.project_name
  lambda_suffix       = "put"
  handler             = "index.handler"
  runtime             = "python3.12"
  filename            = "${path.module}/../app/backend/lambda/todos/put/lambda.zip"
  lambda_role_arn     = module.lambda_role.lambda_role_arn
  apigw_arn           = module.apigw.apigw_arn
  dynamodb_table_name = module.dynamodb.dynamodb_arn
}

module "todo_delete_lambda" {
  source              = "./modules/lambda_function"
  project_name        = var.project_name
  lambda_suffix       = "delete"
  handler             = "index.handler"
  runtime             = "python3.12"
  filename            = "${path.module}/../app/backend/lambda/todos/delete/lambda.zip"
  lambda_role_arn     = module.lambda_role.lambda_role_arn
  apigw_arn           = module.apigw.apigw_arn
  dynamodb_table_name = module.dynamodb.dynamodb_arn
}
