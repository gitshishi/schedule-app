import boto3
import json
import os

dynamodb = boto3.resource("dynamodb")
table = dynamodb.Table(os.environ["TABLE_NAME"])

def handler(event, context):
    try:
        # Cognito JWT から sub を取得
        sub = event["requestContext"]["authorizer"]["jwt"]["claims"]["sub"]
        user_pk = f"USER#{sub}"

        # Path parameter から ToDo ID を取得
        todo_id = event["pathParameters"]["id"]
        sk = f"TODO#{todo_id}"

        # DynamoDB DeleteItem
        table.delete_item(
            Key={
                "pk": user_pk,
                "sk": sk
            }
        )

        return {
            "statusCode": 200,
            "body": json.dumps({"id": todo_id, "deleted": True})
        }

    except Exception as e:
        return {
            "statusCode": 500,
            "body": json.dumps({"error": str(e)})
        }