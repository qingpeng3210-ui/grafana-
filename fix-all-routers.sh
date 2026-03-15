#!/bin/bash

echo "=== Checking and fixing router files ==="

cd /root/comm-platform/services

echo "=== Checking call-service router ==="
cat call-service/router/router.go

echo "=== Fixing call-service router ==="
cat > call-service/router/router.go << 'EOF'
package router

import (
    "call-service/controller"
    "github.com/gin-gonic/gin"
)

func SetupRouter(r *gin.Engine) {
    callController := controller.NewCallController()
    r.GET("/calls", callController.GetCalls)
}
EOF

echo "=== Fixing record-service router ==="
cat > record-service/router/router.go << 'EOF'
package router

import (
    "record-service/controller"
    "github.com/gin-gonic/gin"
)

func SetupRouter(r *gin.Engine) {
    recordController := controller.NewRecordController()
    r.GET("/records", recordController.GetRecords)
}
EOF

echo "=== Fixing alarm-service router ==="
cat > alarm-service/router/router.go << 'EOF'
package router

import (
    "alarm-service/controller"
    "github.com/gin-gonic/gin"
)

func SetupRouter(r *gin.Engine) {
    alarmController := controller.NewAlarmController()
    r.GET("/alarms", alarmController.GetAlarms)
}
EOF

echo "=== Fixing device-service router ==="
cat > device-service/router/router.go << 'EOF'
package router

import (
    "device-service/controller"
    "github.com/gin-gonic/gin"
)

func SetupRouter(r *gin.Engine) {
    deviceController := controller.NewDeviceController()
    r.GET("/devices", deviceController.GetDevices)
}
EOF

echo "=== Restarting all services ==="
pkill -f "go run main.go"
sleep 3

export GOPROXY=https://goproxy.cn,direct

echo "=== Starting device-service ==="
cd /root/comm-platform/services/device-service
nohup go run main.go > device-service.log 2>&1 &
echo "device-service started with PID: $!"

echo "=== Starting call-service ==="
cd /root/comm-platform/services/call-service
nohup go run main.go > call-service.log 2>&1 &
echo "call-service started with PID: $!"

echo "=== Starting record-service ==="
cd /root/comm-platform/services/record-service
nohup go run main.go > record-service.log 2>&1 &
echo "record-service started with PID: $!"

echo "=== Starting alarm-service ==="
cd /root/comm-platform/services/alarm-service
nohup go run main.go > alarm-service.log 2>&1 &
echo "alarm-service started with PID: $!"

echo "=== All services started ==="
sleep 5
netstat -tlnp | grep -E ':(8000|8001|8002|8003|8004)'