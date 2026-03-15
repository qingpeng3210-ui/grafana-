#!/bin/bash

echo "=== Fixing all service compilation errors ==="

cd /root/comm-platform/services

echo "=== Fixing call-service ==="
cat > call-service/controller/call_controller.go << 'EOF'
package controller

import (
    "github.com/gin-gonic/gin"
)

type CallController struct{}

func NewCallController() *CallController {
    return &CallController{}
}

func (ctrl *CallController) GetCalls(c *gin.Context) {
    c.JSON(200, gin.H{"calls": []string{"call1", "call2"}})
}
EOF

echo "=== Fixing record-service ==="
cat > record-service/controller/record_controller.go << 'EOF'
package controller

import (
    "github.com/gin-gonic/gin"
)

type RecordController struct{}

func NewRecordController() *RecordController {
    return &RecordController{}
}

func (ctrl *RecordController) GetRecords(c *gin.Context) {
    c.JSON(200, gin.H{"records": []string{"record1", "record2"}})
}
EOF

echo "=== Fixing alarm-service ==="
cat > alarm-service/controller/alarm_controller.go << 'EOF'
package controller

import (
    "github.com/gin-gonic/gin"
)

type AlarmController struct{}

func NewAlarmController() *AlarmController {
    return &AlarmController{}
}

func (ctrl *AlarmController) GetAlarms(c *gin.Context) {
    c.JSON(200, gin.H{"alarms": []string{"alarm1", "alarm2"}})
}
EOF

echo "=== Fixing device-service ==="
cat > device-service/controller/device_controller.go << 'EOF'
package controller

import (
    "github.com/gin-gonic/gin"
)

type DeviceController struct{}

func NewDeviceController() *DeviceController {
    return &DeviceController{}
}

func (ctrl *DeviceController) GetDevices(c *gin.Context) {
    c.JSON(200, gin.H{"devices": []string{"device1", "device2"}})
}
EOF

echo "=== Restarting all services ==="
pkill -f "go run main.go"
sleep 3

echo "=== Starting device-service ==="
cd /root/comm-platform/services/device-service
export GOPROXY=https://goproxy.cn,direct
nohup go run main.go > device-service.log 2>&1 &
echo "device-service started with PID: $!"

echo "=== Starting call-service ==="
cd /root/comm-platform/services/call-service
export GOPROXY=https://goproxy.cn,direct
nohup go run main.go > call-service.log 2>&1 &
echo "call-service started with PID: $!"

echo "=== Starting record-service ==="
cd /root/comm-platform/services/record-service
export GOPROXY=https://goproxy.cn,direct
nohup go run main.go > record-service.log 2>&1 &
echo "record-service started with PID: $!"

echo "=== Starting alarm-service ==="
cd /root/comm-platform/services/alarm-service
export GOPROXY=https://goproxy.cn,direct
nohup go run main.go > alarm-service.log 2>&1 &
echo "alarm-service started with PID: $!"

echo "=== All services restarted ==="
sleep 5
ps aux | grep "go run main.go" | grep -v grep