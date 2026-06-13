import json
import boto3
import os
from datetime import datetime

def handler(event, context):
    logs = boto3.client("logs", region_name="us-east-1")
    log_group  = os.environ["LOG_GROUP_NAME"]
    log_stream = os.environ["LOG_STREAM_NAME"]

    for record in event["Records"]:
        message = json.loads(record["body"])

        log_message = f"🚨 URGENCIA: {message['message']} | " \
                      f"Sensor: {message['device_id']} | " \
                      f"Valor: {message['value']} | " \
                      f"Timestamp: {message['timestamp']}"

        print(log_message)

        try:
            logs.create_log_stream(
                logGroupName=log_group,
                logStreamName=log_stream
            )
        except logs.exceptions.ResourceAlreadyExistsException:
            pass

        logs.put_log_events(
            logGroupName=log_group,
            logStreamName=log_stream,
            logEvents=[{
                "timestamp": int(datetime.utcnow().timestamp() * 1000),
                "message":   log_message
            }]
        )

    return {"statusCode": 200}