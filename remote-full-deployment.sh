#!/bin/bash

echo "========================================="
echo "远程主机完整部署脚本"
echo "========================================="

# 配置Go代理
export GOPROXY=https://goproxy.cn,direct
export GO111MODULE=on

# 创建日志目录
mkdir -p /opt/comm-platform/logs

# 步骤1：编译所有Go服务
echo "========================================="
echo "步骤1: 编译所有Go服务"
echo "========================================="

cd /opt/comm-platform/services/user-service
echo "[1/5] 编译user-service..."
go build -o user-service main.go
if [ $? -eq 0 ]; then
    echo "user-service编译成功"
else
    echo "user-service编译失败"
    exit 1
fi

cd /opt/comm-platform/services/device-service
echo "[2/5] 编译device-service..."
go build -o device-service main.go
if [ $? -eq 0 ]; then
    echo "device-service编译成功"
else
    echo "device-service编译失败"
    exit 1
fi

cd /opt/comm-platform/services/call-service
echo "[3/5] 编译call-service..."
go build -o call-service main.go
if [ $? -eq 0 ]; then
    echo "call-service编译成功"
else
    echo "call-service编译失败"
    exit 1
fi

cd /opt/comm-platform/services/record-service
echo "[4/5] 编译record-service..."
go build -o record-service main.go
if [ $? -eq 0 ]; then
    echo "record-service编译成功"
else
    echo "record-service编译失败"
    exit 1
fi

cd /opt/comm-platform/services/alarm-service
echo "[5/5] 编译alarm-service..."
go build -o alarm-service main.go
if [ $? -eq 0 ]; then
    echo "alarm-service编译成功"
else
    echo "alarm-service编译失败"
    exit 1
fi

echo "========================================="
echo "所有Go服务编译完成！"
echo "========================================="

# 步骤2：为每个服务创建Dockerfile
echo "========================================="
echo "步骤2: 为每个服务创建Dockerfile"
echo "========================================="

cd /opt/comm-platform/services/user-service
echo "创建user-service Dockerfile..."
cat > Dockerfile << 'EOF'
FROM alpine:latest
RUN apk add --no-cache ca-certificates tzdata
WORKDIR /app
COPY user-service .
EXPOSE 8001
CMD ["./user-service"]
EOF

cd /opt/comm-platform/services/device-service
echo "创建device-service Dockerfile..."
cat > Dockerfile << 'EOF'
FROM alpine:latest
RUN apk add --no-cache ca-certificates tzdata
WORKDIR /app
COPY device-service .
EXPOSE 8002
CMD ["./device-service"]
EOF

cd /opt/comm-platform/services/call-service
echo "创建call-service Dockerfile..."
cat > Dockerfile << 'EOF'
FROM alpine:latest
RUN apk add --no-cache ca-certificates tzdata
WORKDIR /app
COPY call-service .
EXPOSE 8003
CMD ["./call-service"]
EOF

cd /opt/comm-platform/services/record-service
echo "创建record-service Dockerfile..."
cat > Dockerfile << 'EOF'
FROM alpine:latest
RUN apk add --no-cache ca-certificates tzdata
WORKDIR /app
COPY record-service .
EXPOSE 8004
CMD ["./record-service"]
EOF

cd /opt/comm-platform/services/alarm-service
echo "创建alarm-service Dockerfile..."
cat > Dockerfile << 'EOF'
FROM alpine:latest
RUN apk add --no-cache ca-certificates tzdata
WORKDIR /app
COPY alarm-service .
EXPOSE 8005
CMD ["./alarm-service"]
EOF

echo "所有Dockerfile创建完成"

# 步骤3：构建Docker镜像
echo "========================================="
echo "步骤3: 构建Docker镜像"
echo "========================================="

cd /opt/comm-platform/services/user-service
echo "[1/5] 构建user-service镜像..."
docker build -t comm-platform-user-service:latest .
if [ $? -eq 0 ]; then
    echo "user-service镜像构建成功"
else
    echo "user-service镜像构建失败"
    exit 1
fi

cd /opt/comm-platform/services/device-service
echo "[2/5] 构建device-service镜像..."
docker build -t comm-platform-device-service:latest .
if [ $? -eq 0 ]; then
    echo "device-service镜像构建成功"
else
    echo "device-service镜像构建失败"
    exit 1
fi

cd /opt/comm-platform/services/call-service
echo "[3/5] 构建call-service镜像..."
docker build -t comm-platform-call-service:latest .
if [ $? -eq 0 ]; then
    echo "call-service镜像构建成功"
else
    echo "call-service镜像构建失败"
    exit 1
fi

cd /opt/comm-platform/services/record-service
echo "[4/5] 构建record-service镜像..."
docker build -t comm-platform-record-service:latest .
if [ $? -eq 0 ]; then
    echo "record-service镜像构建成功"
else
    echo "record-service镜像构建失败"
    exit 1
fi

cd /opt/comm-platform/services/alarm-service
echo "[5/5] 构建alarm-service镜像..."
docker build -t comm-platform-alarm-service:latest .
if [ $? -eq 0 ]; then
    echo "alarm-service镜像构建成功"
else
    echo "alarm-service镜像构建失败"
    exit 1
fi

echo "========================================="
echo "所有Docker镜像构建完成！"
echo "========================================="

# 步骤4：启动所有Docker容器
echo "========================================="
echo "步骤4: 启动所有Docker容器"
echo "========================================="

# 停止旧容器
echo "停止旧容器..."
docker stop comm-user-service comm-device-service comm-call-service comm-record-service comm-alarm-service 2>/dev/null
docker rm comm-user-service comm-device-service comm-call-service comm-record-service comm-alarm-service 2>/dev/null

# 启动新容器
echo "[1/5] 启动user-service容器..."
docker run -d --name comm-user-service --network comm-network -p 8001:8001 \
  -e DB_HOST=comm-mysql -e DB_PORT=3306 -e DB_USER=comm_user \
  -e DB_PASSWORD=comm123456 -e DB_NAME=comm_platform \
  -e REDIS_HOST=comm-redis -e REDIS_PORT=6379 \
  -e NATS_HOST=comm-nats -e NATS_PORT=4222 \
  --restart unless-stopped comm-platform-user-service:latest
if [ $? -eq 0 ]; then
    echo "user-service容器启动成功"
else
    echo "user-service容器启动失败"
    exit 1
fi

echo "[2/5] 启动device-service容器..."
docker run -d --name comm-device-service --network comm-network -p 8002:8002 \
  -e DB_HOST=comm-mysql -e DB_PORT=3306 -e DB_USER=comm_user \
  -e DB_PASSWORD=comm123456 -e DB_NAME=comm_platform \
  -e REDIS_HOST=comm-redis -e REDIS_PORT=6379 \
  -e NATS_HOST=comm-nats -e NATS_PORT=4222 \
  --restart unless-stopped comm-platform-device-service:latest
if [ $? -eq 0 ]; then
    echo "device-service容器启动成功"
else
    echo "device-service容器启动失败"
    exit 1
fi

echo "[3/5] 启动call-service容器..."
docker run -d --name comm-call-service --network comm-network -p 8003:8003 \
  -e DB_HOST=comm-mysql -e DB_PORT=3306 -e DB_USER=comm_user \
  -e DB_PASSWORD=comm123456 -e DB_NAME=comm_platform \
  -e REDIS_HOST=comm-redis -e REDIS_PORT=6379 \
  -e NATS_HOST=comm-nats -e NATS_PORT=4222 \
  --restart unless-stopped comm-platform-call-service:latest
if [ $? -eq 0 ]; then
    echo "call-service容器启动成功"
else
    echo "call-service容器启动失败"
    exit 1
fi

echo "[4/5] 启动record-service容器..."
docker run -d --name comm-record-service --network comm-network -p 8004:8004 \
  -e DB_HOST=comm-mysql -e DB_PORT=3306 -e DB_USER=comm_user \
  -e DB_PASSWORD=comm123456 -e DB_NAME=comm_platform \
  -e REDIS_HOST=comm-redis -e REDIS_PORT=6379 \
  -e NATS_HOST=comm-nats -e NATS_PORT=4222 \
  --restart unless-stopped comm-platform-record-service:latest
if [ $? -eq 0 ]; then
    echo "record-service容器启动成功"
else
    echo "record-service容器启动失败"
    exit 1
fi

echo "[5/5] 启动alarm-service容器..."
docker run -d --name comm-alarm-service --network comm-network -p 8005:8005 \
  -e DB_HOST=comm-mysql -e DB_PORT=3306 -e DB_USER=comm_user \
  -e DB_PASSWORD=comm123456 -e DB_NAME=comm_platform \
  -e REDIS_HOST=comm-redis -e REDIS_PORT=6379 \
  -e NATS_HOST=comm-nats -e NATS_PORT=4222 \
  --restart unless-stopped comm-platform-alarm-service:latest
if [ $? -eq 0 ]; then
    echo "alarm-service容器启动成功"
else
    echo "alarm-service容器启动失败"
    exit 1
fi

echo "========================================="
echo "等待服务启动..."
echo "========================================="
sleep 5

# 检查服务状态
echo "========================================="
echo "服务状态检查"
echo "========================================="
docker ps | grep comm-

echo "========================================="
echo "后端服务部署完成！"
echo "========================================="

# 步骤5：部署前端服务
echo "========================================="
echo "步骤5: 部署前端服务"
echo "========================================="

echo "构建前端..."
cd /opt/comm-platform/frontend
npm install
npm run build

echo "配置Nginx..."
cat > /opt/comm-platform/deploy/nginx/conf.d/comm-platform.conf << 'EOF'
server {
    listen 80;
    server_name _;

    location / {
        root /opt/comm-platform/frontend/dist;
        index index.html;
        try_files $uri $uri/ /index.html;
    }

    location /api/v1/user/ {
        proxy_pass http://127.0.0.1:8001/api/v1/user/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }

    location /api/v1/auth/ {
        proxy_pass http://127.0.0.1:8001/api/v1/auth/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }

    location /api/v1/device/ {
        proxy_pass http://127.0.0.1:8002/api/v1/device/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }

    location /api/v1/call/ {
        proxy_pass http://127.0.0.1:8003/api/v1/call/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }

    location /api/v1/record/ {
        proxy_pass http://127.0.0.1:8004/api/v1/record/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }

    location /api/v1/alarm/ {
        proxy_pass http://127.0.0.1:8005/api/v1/alarm/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }
}
EOF

echo "重启Nginx..."
docker restart comm-nginx

echo "========================================="
echo "前端服务部署完成！"
echo "========================================="

echo "========================================="
echo "部署完成！"
echo "========================================="

echo "访问地址:"
echo "前端: http://192.168.100.229"
echo "用户服务: http://192.168.100.229:8001"
echo "设备服务: http://192.168.100.229:8002"
echo "通话服务: http://192.168.100.229:8003"
echo "录像服务: http://192.168.100.229:8004"
echo "报警服务: http://192.168.100.229:8005"
echo ""

echo "默认登录账号:"
echo "用户名: admin"
echo "密码: admin123"
echo ""

echo "========================================="
echo "常用命令:"
echo "========================================="
echo "查看服务状态:"
echo "ssh root@192.168.100.229 'docker ps | grep comm-'"
echo ""
echo "查看服务日志:"
echo "ssh root@192.168.100.229 'docker logs comm-user-service -f'"
echo "ssh root@192.168.100.229 'docker logs comm-device-service -f'"
echo "ssh root@192.168.100.229 'docker logs comm-call-service -f'"
echo "ssh root@192.168.100.229 'docker logs comm-record-service -f'"
echo "ssh root@192.168.100.229 'docker logs comm-alarm-service -f'"
echo "ssh root@192.168.100.229 'docker logs comm-nginx -f'"
echo ""
echo "停止所有服务:"
echo "ssh root@192.168.100.229 'docker stop comm-user-service comm-device-service comm-call-service comm-record-service comm-alarm-service comm-nginx'"
echo ""
echo "启动所有服务:"
echo "ssh root@192.168.100.229 'docker start comm-user-service comm-device-service comm-call-service comm-record-service comm-alarm-service comm-nginx'"
echo ""
echo "重启所有服务:"
echo "ssh root@192.168.100.229 'docker restart comm-user-service comm-device-service comm-call-service comm-record-service comm-alarm-service comm-nginx'"
echo "========================================="