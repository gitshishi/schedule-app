import boto3
import json
import os
import uuid
from datetime import datetime, timezone

dynamodb = boto3.resource("dynamodb")
table = dynamodb.Table(os.environ["TABLE_NAME"])

def handler(event, context):
    try:
        # Cognito JWT から sub を取得
        sub = event["requestContext"]["authorizer"]["jwt"]["claims"]["sub"]
        user_pk = f"USER#{sub}"

        body = json.loads(event.get("body", "{}"))
        title = body.get("title")

        if not title:
            return {
                "statusCode": 400,
                "body": json.dumps({"error": "title is required"})
            }

        todo_id = str(uuid.uuid4())
        sk = f"TODO#{todo_id}"

        item = {
            "pk": user_pk,
            "sk": sk,
            "title": title,
            "done": False,
            "created_at": datetime.now(timezone.utc).isoformat()
        }

        table.put_item(Item=item)

        return {
            "statusCode": 200,
            "body": json.dumps({"id": todo_id, "title": title})
        }

    except Exception as e:
        return {
            "statusCode": 500,
            "body": json.dumps({"error": str(e)})
        }