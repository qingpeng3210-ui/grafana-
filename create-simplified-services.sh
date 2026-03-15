#!/bin/bash

echo "=== Creating simplified main.go files ==="

cd /root/comm-platform/services

echo "=== Creating simplified call-service main.go ==="
cat > call-service/main.go << 'EOF'
package main

import (
    "call-service/controller"
    "log"
    "github.com/gin-gonic/gin"
)

func main() {
    r := gin.Default()
    callController := controller.NewCallController()
    r.GET("/calls", callController.GetCalls)
    log.Println("Call service starting on port 8002")
    r.Run(":8002")
}
EOF

echo "=== Creating simplified record-service main.go ==="
cat > record-service/main.go << 'EOF'
package main

import (
    "record-service/controller"
    "log"
    "github.com/gin-gonic/gin"
)

func main() {
    r := gin.Default()
    recordController := controller.NewRecordController()
    r.GET("/records", recordController.GetRecords)
    log.Println("Record service starting on port 8003")
    r.Run(":8003")
}
EOF

echo "=== Creating simplified alarm-service main.go ==="
cat > alarm-service/main.go << 'EOF'
package main

import (
    "alarm-service/controller"
    "log"
    "github.com/gin-gonic/gin"
)

func main() {
    r := gin.Default()
    alarmController := controller.NewAlarmController()
    r.GET("/alarms", alarmController.GetAlarms)
    log.Println("Alarm service starting on port 8004")
    r.Run(":8004")
}
EOF

echo "=== Creating simplified device-service main.go ==="
cat > device-service/main.go << 'EOF'
package main

import (
    "device-service/controller"
    "log"
    "github.com/gin-gonic/gin"
)

func main() {
    r := gin.Default()
    deviceController := controller.NewDeviceController()
    r.GET("/devices", deviceController.GetDevices)
    log.Println("Device service starting on port 8001")
    r.Run(":8001")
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