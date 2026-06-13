import json
import boto3
import os

def handler(event, context):
    sqs = boto3.client("sqs", region_name="us-east-1")
    queue_url = os.environ["SQS_QUEUE_URL"]

    payload = json.loads(event["payload"]) if isinstance(event.get("payload"), str) else event

    message = {
        "alert_type": "HIGH_TEMPERATURE",
        "device_id":  payload.get("device_id", "unknown"),
        "value":      payload.get("value", 0),
        "timestamp":  payload.get("timestamp", ""),
        "message":    f"ALERTA: Temperatura crítica {payload.get('value')}°C"
    }

    sqs.send_message(
        QueueUrl=queue_url,
        MessageBody=json.dumps(message)
    )

    print(f"Alerta enviada a SQS: {message}")
    return {"statusCode": 200, "body": "Alerta enviada"}