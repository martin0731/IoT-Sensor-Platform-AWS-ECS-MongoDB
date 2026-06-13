import json
import boto3
import os
from pymongo import MongoClient
from datetime import datetime
from urllib.parse import unquote_plus  # <-- AÑADIR ESTA LÍNEA

def handler(event, context):
    # 1. Leer el archivo JSON que llegó a S3
    s3     = boto3.client("s3")
    bucket = event["Records"][0]["s3"]["bucket"]["name"]
    key    = unquote_plus(event["Records"][0]["s3"]["object"]["key"])  # <-- DECODIFICAR

    print(f"Archivo recibido: s3://{bucket}/{key}")

    try:
        response = s3.get_object(Bucket=bucket, Key=key)
        content  = response["Body"].read().decode("utf-8")
        data     = json.loads(content)
    except Exception as e:
        print(f"Error leyendo archivo: {e}")
        raise e

    # 2. Conectarse a MongoDB
    mongo_uri  = os.environ["MONGODB_URI"]
    
    
    client     = MongoClient(mongo_uri, serverSelectionTimeoutMS=5000)
    db         = client[os.environ["MONGODB_DATABASE"]]
    collection = db["sensor_history"]

    # 3. Agregar metadatos antes de insertar
    data["_ingested_at"] = datetime.utcnow().isoformat()
    data["_s3_key"]      = key

    # 4. Insertar en MongoDB
    result = collection.insert_one(data)
    print(f"Insertado en MongoDB con id: {result.inserted_id}")

    client.close()

    return {
        "statusCode": 200,
        "body": json.dumps({
            "message": "Insertado correctamente",
            "id": str(result.inserted_id)
        })
    }