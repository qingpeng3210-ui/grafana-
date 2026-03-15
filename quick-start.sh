#!/bin/bash

echo "========================================="
echo "通信平台快速启动脚本"
echo "========================================="

# 1. 创建日志目录
echo "步骤1: 创建日志目录..."
mkdir -p /opt/comm-platform/logs

# 2. 配置Go代理
echo "步骤2: 配置Go代理..."
export GOPROXY=https://goproxy.cn,direct
export GO111MODULE=on
export GOSUMDB=off

# 3. 编译user-service
echo "步骤3: 编译user-service..."
cd /opt/comm-platform/services/user-service
go build -mod=mod -o user-service main.go
if [ $? -eq 0 ]; then
    echo "user-service编译成功"
else
    echo "user-service编译失败"
    exit 1
fi

# 4. 编译device-service
echo "步骤4: 编译device-service..."
cd /opt/comm-platform/services/device-service
go build -mod=mod -o device-service main.go
if [ $? -eq 0 ]; then
    echo "device-service编译成功"
else
    echo "device-service编译失败"
    exit 1
fi

# 5. 编译call-service
echo "步骤5: 编译call-service..."
cd /opt/comm-platform/services/call-service
go build -mod=mod -o call-service main.go
if [ $? -eq 0 ]; then
    echo "call-service编译成功"
else
    echo "call-service编译失败"
    exit 1
fi

# 6. 编译record-service
echo "步骤6: 编译record-service..."
cd /opt/comm-platform/services/record-service
go build -mod=mod -o record-service main.go
if [ $? -eq 0 ]; then
    echo "record-service编译成功"
else
    echo "record-service编译失败"
    exit 1
fi

# 7. 编译alarm-service
echo "步骤7: 编译alarm-service..."
cd /opt/comm-platform/services/alarm-service
go build -mod=mod -o alarm-service main.go
if [ $? -eq 0 ]; then
    echo "alarm-service编译成功"
else
    echo "alarm-service编译失败"
    exit 1
fi

echo "========================================="
echo "所有服务编译完成！"
echo "========================================="

# 8. 启动user-service
echo "步骤8: 启动user-service..."
cd /opt/comm-platform/services/user-service
if [ -f user-service ]; then
    nohup ./user-service > /opt/comm-platform/logs/user-service.log 2>&1 &
    echo $! > /opt/comm-platform/logs/user-service.pid
    echo "user-service已启动 (PID: $(cat /opt/comm-platform/logs/user-service.pid))"
else
    echo "user-service未找到"
    exit 1
fi

# 9. 启动device-service
echo "步骤9: 启动device-service..."
cd /opt/comm-platform/services/device-service
if [ -f device-service ]; then
    nohup ./device-service > /opt/comm-platform/logs/device-service.log 2>&1 &
    echo $! > /opt/comm-platform/logs/device-service.pid
    echo "device-service已启动 (PID: $(cat /opt/comm-platform/logs/device-service.pid))"
else
    echo "device-service未找到"
    exit 1
fi

# 10. 启动call-service
echo "步骤10: 启动call-service..."
cd /opt/comm-platform/services/call-service
if [ -f call-service ]; then
    nohup ./call-service > /opt/comm-platform/logs/call-service.log 2>&1 &
    echo $! > /opt/comm-platform/logs/call-service.pid
    echo "call-service已启动 (PID: $(cat /opt/comm-platform/logs/call-service.pid))"
else
    echo "call-service未找到"
    exit 1
fi

# 11. 启动record-service
echo "步骤11: 启动record-service..."
cd /opt/comm-platform/services/record-service
if [ -f record-service ]; then
    nohup ./record-service > /opt/comm-platform/logs/record-service.log 2>&1 &
    echo $! > /opt/comm-platform/logs/record-service.pid
    echo "record-service已启动 (PID: $(cat /opt/comm-platform/logs/record-service.pid))"
else
    echo "record-service未找到"
    exit 1
fi

# 12. 启动alarm-service
echo "步骤12: 启动alarm-service..."
cd /opt/comm-platform/services/alarm-service
if [ -f alarm-service ]; then
    nohup ./alarm-service > /opt/comm-platform/logs/alarm-service.log 2>&1 &
    echo $! > /opt/comm-platform/logs/alarm-service.pid
    echo "alarm-service已启动 (PID: $(cat /opt/comm-platform/logs/alarm-service.pid))"
else
    echo "alarm-service未找到"
    exit 1
fi

# 13. 等待服务启动
echo "步骤13: 等待服务启动..."
sleep 5

# 14. 检查服务状态
echo "========================================="
echo "服务状态检查"
echo "========================================="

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
echo "启动完成！"
echo "========================================="
echo "查看日志: tail -f /opt/comm-platform/logs/*.log"
echo "停止服务: bash /opt/comm-platform/stop-services.sh"
echo "========================================="