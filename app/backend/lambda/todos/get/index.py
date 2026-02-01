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

        # DynamoDB Query
        response = table.query(
            KeyConditionExpression=boto3.dynamodb.conditions.Key("pk").eq(user_pk) &
                                   boto3.dynamodb.conditions.Key("sk").begins_with("TODO#")
        )

        items = response.get("Items", [])

        return {
            "statusCode": 200,
            "body": json.dumps(items)
        }

    except Exception as e:
        return {
            "statusCode": 500,
            "body": json.dumps({"error": str(e)})
        }