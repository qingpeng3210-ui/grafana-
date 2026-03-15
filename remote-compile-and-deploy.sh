#!/bin/bash

echo "========================================="
echo "远程主机编译和部署脚本"
echo "========================================="

# 配置环境
export GOPROXY=https://goproxy.cn,direct
export GO111MODULE=on

# 创建日志目录
mkdir -p /opt/comm-platform/logs

# 编译user-service
echo "[1/5] 编译user-service..."
cd /opt/comm-platform/services/user-service
go build -o user-service main.go
if [ $? -eq 0 ]; then
    echo "user-service编译成功"
else
    echo "user-service编译失败"
    exit 1
fi

# 编译device-service
echo "[2/5] 编译device-service..."
cd /opt/comm-platform/services/device-service
go build -o device-service main.go
if [ $? -eq 0 ]; then
    echo "device-service编译成功"
else
    echo "device-service编译失败"
    exit 1
fi

# 编译call-service
echo "[3/5] 编译call-service..."
cd /opt/comm-platform/services/call-service
go build -o call-service main.go
if [ $? -eq 0 ]; then
    echo "call-service编译成功"
else
    echo "call-service编译失败"
    exit 1
fi

# 编译record-service
echo "[4/5] 编译record-service..."
cd /opt/comm-platform/services/record-service
go build -o record-service main.go
if [ $? -eq 0 ]; then
    echo "record-service编译成功"
else
    echo "record-service编译失败"
    exit 1
fi

# 编译alarm-service
echo "[5/5] 编译alarm-service..."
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

# 启动所有服务
echo "开始启动所有服务..."

# 启动user-service
echo "[1/5] 启动user-service..."
cd /opt/comm-platform/services/user-service
nohup ./user-service > /opt/comm-platform/logs/user-service.log 2>&1 &
echo $! > /opt/comm-platform/logs/user-service.pid
echo "user-service已启动 (PID: $(cat /opt/comm-platform/logs/user-service.pid))"

# 启动device-service
echo "[2/5] 启动device-service..."
cd /opt/comm-platform/services/device-service
nohup ./device-service > /opt/comm-platform/logs/device-service.log 2>&1 &
echo $! > /opt/comm-platform/logs/device-service.pid
echo "device-service已启动 (PID: $(cat /opt/comm-platform/logs/device-service.pid))"

# 启动call-service
echo "[3/5] 启动call-service..."
cd /opt/comm-platform/services/call-service
nohup ./call-service > /opt/comm-platform/logs/call-service.log 2>&1 &
echo $! > /opt/comm-platform/logs/call-service.pid
echo "call-service已启动 (PID: $(cat /opt/comm-platform/logs/call-service.pid))"

# 启动record-service
echo "[4/5] 启动record-service..."
cd /opt/comm-platform/services/record-service
nohup ./record-service > /opt/comm-platform/logs/record-service.log 2>&1 &
echo $! > /opt/comm-platform/logs/record-service.pid
echo "record-service已启动 (PID: $(cat /opt/comm-platform/logs/record-service.pid))"

# 启动alarm-service
echo "[5/5] 启动alarm-service..."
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
echo "========================================="
echo "查看日志: tail -f /opt/comm-platform/logs/*.log"
echo "检查服务: ps aux | grep -E '(user-service|device-service|call-service|record-service|alarm-service)'"
echo "========================================="