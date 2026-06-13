from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
import boto3
import os
from pymongo import MongoClient
from datetime import datetime
from boto3.dynamodb.conditions import Key

app = FastAPI(title="IoT Sensor API")

# ── Conexiones ───────────────────────────────────────────────

def get_dynamodb():
    dynamodb = boto3.resource(
        "dynamodb",
        region_name=os.environ.get("AWS_REGION", "us-east-1")
    )
    return dynamodb.Table(os.environ.get("DYNAMODB_TABLE", "SensorData-lab"))

def get_mongodb():
    client = MongoClient(
        os.environ["MONGODB_URI"],
        serverSelectionTimeoutMS=5000
    )
    return client[os.environ.get("MONGODB_DATABASE", "iot_db")]

# ── Modelos ───────────────────────────────────────────────────

class Sensor(BaseModel):
    device_id: str
    sensor_type: str
    location: str = "unknown"

# ── Endpoints ────────────────────────────────────────────────

@app.get("/sensors")
def get_sensors():
    """Lista todos los sensores existentes en DynamoDB"""
    table = get_dynamodb()
    response = table.scan()
    return {"sensors": response.get("Items", [])}


@app.post("/sensors")
def create_sensor(sensor: Sensor):
    """Agrega un nuevo sensor a DynamoDB"""
    table = get_dynamodb()
    item = {
        "device_id":   sensor.device_id,
        "sensor_type": sensor.sensor_type,
        "location":    sensor.location,
        "created_at":  datetime.utcnow().isoformat()
    }
    table.put_item(Item=item)
    return {"message": "Sensor creado", "sensor": item}


@app.get("/sensor/{device_id}/current")
def get_current(device_id: str):
    """Obtiene el dato más reciente del sensor en DynamoDB"""
    table = get_dynamodb()
    response = table.get_item(Key={"device_id": device_id})
    item = response.get("Item")
    if not item:
        raise HTTPException(status_code=404, detail="Sensor no encontrado")
    return {"current": item}


@app.get("/sensor/{device_id}/recent")
def get_recent(device_id: str):
    """Obtiene los últimos 10 eventos del sensor en MongoDB"""
    db = get_mongodb()
    items = list(
        db["sensor_history"]
        .find({"device_id": device_id}, {"_id": 0})
        .sort("timestamp", -1)
        .limit(10)
    )
    if not items:
        raise HTTPException(status_code=404, detail="No hay eventos recientes para este sensor")
    return {"recent": items}


@app.get("/sensor/{device_id}/history")
def get_history(device_id: str):
    """Obtiene el histórico completo del sensor en MongoDB"""
    db = get_mongodb()
    items = list(
        db["sensor_history"]
        .find({"device_id": device_id}, {"_id": 0})
        .sort("timestamp", -1)
    )
    if not items:
        raise HTTPException(status_code=404, detail="No hay historial para este sensor")
    return {"history": items}


@app.get("/health")
def health():
    return {"status": "ok"}