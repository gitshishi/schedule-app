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

        body = json.loads(event.get("body", "{}"))
        title = body.get("title")
        done = body.get("done")

        if title is None and done is None:
            return {
                "statusCode": 400,
                "body": json.dumps({"error": "title or done is required"})
            }

        # UpdateExpression を動的に構築
        update_expr = []
        expr_attr_values = {}

        if title is not None:
            update_expr.append("title = :title")
            expr_attr_values[":title"] = title

        if done is not None:
            update_expr.append("done = :done")
            expr_attr_values[":done"] = done

        update_expression = "SET " + ", ".join(update_expr)

        table.update_item(
            Key={"pk": user_pk, "sk": sk},
            UpdateExpression=update_expression,
            ExpressionAttributeValues=expr_attr_values
        )

        return {
            "statusCode": 200,
            "body": json.dumps({"id": todo_id, "updated": True})
        }

    except Exception as e:
        return {
            "statusCode": 500,
            "body": json.dumps({"error": str(e)})
        }