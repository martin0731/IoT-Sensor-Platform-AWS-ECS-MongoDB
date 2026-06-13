# IoT Edge Gateway to AWS Cloud Pipeline

A complete IoT platform that simulates sensor devices, routes data through an Edge Gateway to AWS IoT Core, and stores it in multiple databases for real-time and historical analysis. The system includes alerting, a REST API deployed on ECS, and full infrastructure as code with Terraform.
---

## Author

**Martin Estrada Agudelo** — [github.com/martin0731](https://github.com/martin0731)

---

## Architecture

```
Local Environment (Docker Compose)
├── sensor-temp-01      → Temperature sensor (every 5s)
├── sensor-humidity-01  → Humidity sensor (every 7s)
├── sensor-wind-01      → Wind speed sensor (every 6s)
└── mosquitto           → MQTT broker + TLS bridge to AWS

AWS Cloud (Learner Lab)
├── AWS IoT Core        → Message router
│   ├── Rule 1          → DynamoDB (hot data / current state)
│   ├── Rule 2          → S3 (cold data / historical archive)
│   └── Rule 3          → Lambda Alert (temperature > 35°C)
├── Lambda s3-to-mongodb → Reads S3 files → inserts into MongoDB
├── Lambda alert         → Sends message to SQS
├── Lambda cloudwatch    → Reads SQS → writes urgent log to CloudWatch
├── MongoDB (EC2)        → Full historical data
├── DynamoDB             → Current state of each sensor
├── S3                   → Raw JSON archive partitioned by date
└── API FastAPI (ECS)    → Unified REST API
```

---

## Tech Stack

| Layer | Technology |
|---|---|
| Sensors | Python + paho-mqtt |
| Edge Broker | Eclipse Mosquitto 2.x |
| Infrastructure | Terraform |
| Containerization | Docker + Docker Compose |
| Cloud | AWS (IoT Core, Lambda, DynamoDB, S3, ECS, SQS, CloudWatch) |
| Database | DynamoDB + MongoDB 7.0 |
| API | FastAPI + Uvicorn |
| Container Registry | Amazon ECR |

---

## Project Structure

```
.
├── api/
│   ├── main.py
│   ├── requirements.txt
│   └── Dockerfile
├── edge_gateway/
│   ├── Dockerfile
│   ├── mosquitto.conf
│   └── certs/
├── python_device/
│   ├── sensor_simulator.py
│   ├── requirements.txt
│   └── Dockerfile
├── terraform/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── data.tf
│   └── modules/
│       ├── networking/
│       ├── storage/
│       ├── database/
│       ├── iot/
│       ├── lambdas/
│       └── compute/
├── docker-compose.yml
├── Makefile
└── .gitignore
```

---

## Prerequisites

- Terraform installed
- Docker and Docker Compose installed
- AWS Learner Lab credentials configured in `~/.aws/credentials`
- AWS CLI installed

---

## Getting Started

### 1. Configure credentials

Copy your AWS Learner Lab credentials to `~/.aws/credentials`, then create the `.env` file:

```bash
cat > .env << EOF
AWS_ACCESS_KEY_ID=$(aws configure get aws_access_key_id)
AWS_SECRET_ACCESS_KEY=$(aws configure get aws_secret_access_key)
AWS_SESSION_TOKEN=$(aws configure get aws_session_token)
EOF
```

### 2. Deploy AWS infrastructure

```bash
make aws-up
```

### 3. Open Docker Desktop

Make sure Docker Desktop is running before the next step.

### 4. Start local containers

```bash
make local-up
```

### 5. Update Lambda MongoDB connection

```bash
cd terraform
aws lambda update-function-configuration \
  --function-name iot-edge-lab-s3-to-mongodb \
  --environment "Variables={MONGODB_URI=mongodb://iot_app:AppPass456@$(terraform output -raw mongodb_private_ip):27017/iot_db?authSource=iot_db,MONGODB_DATABASE=iot_db}" \
  --no-cli-pager
cd ..
```

### 6. Get service IPs

```bash
# MongoDB public IP (for Compass)
cd terraform && terraform output mongodb_public_ip

# ECS API public IP
aws ecs describe-tasks \
  --cluster iot-edge-lab-cluster \
  --tasks $(aws ecs list-tasks --cluster iot-edge-lab-cluster --query "taskArns[0]" --output text) \
  --query "tasks[0].attachments[0].details[?name=='networkInterfaceId'].value" \
  --output text | xargs -I {} aws ec2 describe-network-interfaces \
  --network-interface-ids {} \
  --query "NetworkInterfaces[0].Association.PublicIp" \
  --output text
```

---

## API Endpoints

Base URL: `http://<ECS_IP>:8000`

| Method | Endpoint | Description | Database |
|---|---|---|---|
| GET | `/sensors` | List all sensors | DynamoDB |
| POST | `/sensors` | Register a new sensor | DynamoDB |
| GET | `/sensor/{id}/current` | Get latest sensor value | DynamoDB |
| GET | `/sensor/{id}/recent` | Get last 10 events | MongoDB |
| GET | `/sensor/{id}/history` | Get full historical data | MongoDB |
| GET | `/health` | Health check | — |

Interactive docs: `http://<ECS_IP>:8000/docs`

---

## Sensor Data Format

```json
{
  "device_id": "sensor-temp-01",
  "sensor_type": "temperature",
  "value": 24.35,
  "timestamp": "2026-06-05T14:00:00+00:00"
}
```

---

## Alert System

When a sensor reports `temperature > 35°C`:

```
IoT Core Rule 3 → Lambda Alert → SQS Queue → Lambda CloudWatch → CloudWatch Logs
```

Log format:

```
🚨 URGENCY: ALERT: Critical temperature 38°C | Sensor: sensor-temp-01 | Value: 38
```

---

## Teardown

```bash
make clean
```

Then go to AWS Academy and click **End Lab**.

> ⚠️ Do NOT run `make clean` if you want to keep your AWS resources running.

---

## Notes

- The EC2 running MongoDB gets a new public IP every time it restarts. Update the Lambda environment variable accordingly.
- ECS task IP may also change on restart. Use the AWS CLI command above to get the current IP.
- AWS Learner Lab sessions expire after 4 hours. Renew credentials and update `.env` when this happens.