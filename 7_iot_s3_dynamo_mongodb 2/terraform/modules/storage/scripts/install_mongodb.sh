#!/bin/bash
set -e

# 1. Instalar Docker
yum update -y
yum install -y docker
systemctl start docker
systemctl enable docker

# 2. Levantar MongoDB con autenticación
docker run -d \
  --name mongodb \
  --restart unless-stopped \
  -p 27017:27017 \
  -e MONGO_INITDB_ROOT_USERNAME=${mongo_username} \
  -e MONGO_INITDB_ROOT_PASSWORD=${mongo_password} \
  -e MONGO_INITDB_DATABASE=${mongo_database} \
  -v /data/mongodb:/data/db \
  mongo:7.0

# 3. Esperar a que MongoDB arranque
sleep 20

# 4. Crear usuario de aplicación y colección
docker exec mongodb mongosh \
  -u ${mongo_username} \
  -p ${mongo_password} \
  --authenticationDatabase admin \
  --eval "
    db = db.getSiblingDB('${mongo_database}');
    db.createUser({
      user: '${mongo_app_username}',
      pwd:  '${mongo_app_password}',
      roles: [{ role: 'readWrite', db: '${mongo_database}' }]
    });
    db.createCollection('sensor_history');
    print('MongoDB listo');
  "