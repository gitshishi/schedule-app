terraform {
  backend "s3" {
    bucket         = "shishiform-tfstate"
    key            = "schedule-app/terraform.tfstate"
    region         = "ap-northeast-1"
    dynamodb_table = "shishiform-tfstate-lock"
    encrypt        = true
  }
}
