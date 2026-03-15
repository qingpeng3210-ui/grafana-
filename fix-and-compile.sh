#!/bin/bash

echo "========================================="
echo "修复并编译所有服务"
echo "========================================="

# 配置环境
export GOPROXY=https://goproxy.cn,direct
export GO111MODULE=on

# 修复user-service
echo "修复user-service..."
cd /opt/comm-platform/services/user-service

# 修复model/user.go - 删除未使用的import
sed -i '5d' model/user.go

# 修复pkg/middleware/jwt.go - 添加time import
sed -i '3a\\    "time"' pkg/middleware/jwt.go

# 修复pkg/middleware/logger.go - 删除未使用的import
sed -i '8d' pkg/middleware/logger.go

# 修复controller/auth_controller.go - 添加middleware和time import
sed -i '8d' controller/auth_controller.go
sed -i '3a\\    "comm-platform/pkg/middleware"\\n    "time"' controller/auth_controller.go
sed -i '47s/\&\[\]time.Time{time.Now()}\[0\]/time.Now()/' controller/auth_controller.go

echo "user-service修复完成"

# 编译user-service
echo "编译user-service..."
go build -o user-service main.go
if [ $? -eq 0 ]; then
    echo "user-service编译成功"
else
    echo "user-service编译失败"
    exit 1
fi

# 复制修复后的文件到其他服务
echo "复制修复后的文件到其他服务..."

# 复制到device-service
cp -r /opt/comm-platform/services/user-service/pkg /opt/comm-platform/services/device-service/
cp -r /opt/comm-platform/services/user-service/model /opt/comm-platform/services/device-service/

# 复制到call-service
cp -r /opt/comm-platform/services/user-service/pkg /opt/comm-platform/services/call-service/
cp -r /opt/comm-platform/services/user-service/model /opt/comm-platform/services/call-service/

# 复制到record-service
cp -r /opt/comm-platform/services/user-service/pkg /opt/comm-platform/services/record-service/
cp -r /opt/comm-platform/services/user-service/model /opt/comm-platform/services/record-service/

# 复制到alarm-service
cp -r /opt/comm-platform/services/user-service/pkg /opt/comm-platform/services/alarm-service/
cp -r /opt/comm-platform/services/user-service/model /opt/comm-platform/services/alarm-service/

echo "文件复制完成"

# 编译其他服务
echo "编译device-service..."
cd /opt/comm-platform/services/device-service
go build -o device-service main.go
if [ $? -eq 0 ]; then
    echo "device-service编译成功"
else
    echo "device-service编译失败"
    exit 1
fi

echo "编译call-service..."
cd /opt/comm-platform/services/call-service
go build -o call-service main.go
if [ $? -eq 0 ]; then
    echo "call-service编译成功"
else
    echo "call-service编译失败"
    exit 1
fi

echo "编译record-service..."
cd /opt/comm-platform/services/record-service
go build -o record-service main.go
if [ $? -eq 0 ]; then
    echo "record-service编译成功"
else
    echo "record-service编译失败"
    exit 1
fi

echo "编译alarm-service..."
cd /opt/comm-platform/services/alarm-service
go build -o alarm-service main.go
if [ $? -eq 0 ]; then
    echo "alarm-service编译成功"
else
    echo "alarm-service编译失败"
    exit 1
fi

echo "========================================="
echo "所有服务编译完成！"
echo "========================================="

# 创建日志目录
mkdir -p /opt/comm-platform/logs

# 启动所有服务
echo "启动所有服务..."

cd /opt/comm-platform/services/user-service
nohup ./user-service > /opt/comm-platform/logs/user-service.log 2>&1 &
echo $! > /opt/comm-platform/logs/user-service.pid
echo "user-service已启动 (PID: $(cat /opt/comm-platform/logs/user-service.pid))"

cd /opt/comm-platform/services/device-service
nohup ./device-service > /opt/comm-platform/logs/device-service.log 2>&1 &
echo $! > /opt/comm-platform/logs/device-service.pid
echo "device-service已启动 (PID: $(cat /opt/comm-platform/logs/device-service.pid))"

cd /opt/comm-platform/services/call-service
nohup ./call-service > /opt/comm-platform/logs/call-service.log 2>&1 &
echo $! > /opt/comm-platform/logs/call-service.pid
echo "call-service已启动 (PID: $(cat /opt/comm-platform/logs/call-service.pid))"

cd /opt/comm-platform/services/record-service
nohup ./record-service > /opt/comm-platform/logs/record-service.log 2>&1 &
echo $! > /opt/comm-platform/logs/record-service.pid
echo "record-service已启动 (PID: $(cat /opt/comm-platform/logs/record-service.pid))"

cd /opt/comm-platform/services/alarm-service
nohup ./alarm-service > /opt/comm-platform/logs/alarm-service.log 2>&1 &
echo $! > /opt/comm-platform/logs/alarm-service.pid
echo "alarm-service已启动 (PID: $(cat /opt/comm-platform/logs/alarm-service.pid))"

echo "========================================="
echo "等待服务启动..."
echo "========================================="
sleep 3

# 检查服务状态
echo "服务状态检查:"
for service in user-service device-service call-service record-service alarm-service; do
    if [ -f /opt/comm-platform/logs/${service}.pid ]; then
        pid=$(cat /opt/comm-platform/logs/${service}.pid)
        if ps -p $pid > /dev/null 2>&1; then
            echo "$service: 运行中 (PID: $pid)"
        else
            echo "$service: 未运行"
        fi
    else
        echo "$service: 未启动"
    fi
done

echo "========================================="
echo "部署完成！"
echo "========================================="
echo "查看日志: tail -f /opt/comm-platform/logs/*.log"
echo "检查服务: ps aux | grep -E '(user-service|device-service|call-service|record-service|alarm-service)'"
echo "========================================="