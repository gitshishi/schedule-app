# schedule-app  
このリポジトリは、AWS を用いて構築した **サーバーレス構成の ToDo アプリ**です。  
インフラは Terraform によりコード化し、GitHub Actions による CI/CD を導入しています。

---

## Features

### **Infrastructure (IaC)**
- Terraform による完全コード化
- S3 + CloudFront によるフロントエンドホスティング
- Cognito（User Pool）による認証
- API Gateway（JWT 認証）
- Lambda（Python）によるアプリケーションロジック
- DynamoDB（PK/SK 設計）によるデータ永続化

### **Application**
- フロントエンド：HTML / JavaScript
- バックエンド：Python Lambda
- JWT を用いた認証付き API 呼び出し

### **CI/CD**
- GitHub Actions による Terraform 自動デプロイ  
  `.github/workflows/terraform-deploy.yml`

---

## Architecture

```
CloudFront → S3（Frontend）
                 ↓
           API Gateway（JWT）
                 ↓
              Lambda
                 ↓
            DynamoDB
```

---

## Directory Structure

```
schedule-app/
├── README.md
├── infra/
│   ├── provider.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── main.tf
│   ├── backend.tf
│   └── modules/
│       ├── cognito/
│       ├── dynamodb/
│       ├── lambda_function/
│       ├── lambda_role/
│       ├── apigw/
│       └── s3_frontend/
├── app/
│   ├── backend/
│   │   └── lambda/
│   │       └── todos/
│   │           ├── post/
│   │           ├── get/
│   │           ├── put/
│   │           └── delete/
│   └── frontend/
│       ├── index.html
│       ├── login.js
│       └── todos.js
└── .github/
    └── workflows/
        └── terraform-deploy.yml
```

---

## ToDo API

| Method | Endpoint        | Description |
|--------|-----------------|-------------|
| POST   | `/todos`        | Create ToDo |
| GET    | `/todos`        | List ToDos |
| PUT    | `/todos/{id}`   | Update ToDo |
| DELETE | `/todos/{id}`   | Delete ToDo |

---

## Tech Stack

### **Infrastructure**
- Terraform
- AWS Cognito
- AWS API Gateway
- AWS Lambda
- AWS DynamoDB
- AWS S3 / CloudFront

### **Application**
- Python (Lambda)
- JavaScript / HTML

### **CI/CD**
- GitHub Actions（Terraform 自動デプロイ）

---

## Deployment

### Terraform
```
cd infra
terraform init
terraform apply
```

### Frontend Upload
```
aws s3 sync app/frontend s3://<frontend-bucket> --delete --exclude "config.json"
aws cloudfront create-invalidation --distribution-id <CF_ID> --paths "/*"
```

