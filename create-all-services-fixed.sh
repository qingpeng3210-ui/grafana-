#!/bin/bash

echo "=== Transferring complete service directories ==="

mkdir -p /root/comm-platform/services
cd /root/comm-platform/services

echo "=== Transferring device-service ==="
mkdir -p device-service/{controller,model,router}
cat > device-service/main.go << 'EOF'
package main

import (
    "log"
    "github.com/gin-gonic/gin"
)

func main() {
    r := gin.Default()
    r.GET("/devices", func(c *gin.Context) {
        c.JSON(200, gin.H{"message": "Device service running"})
    })
    log.Println("Device service starting on port 8001")
    r.Run(":8001")
}
EOF

cat > device-service/go.mod << 'EOF'
module device-service

go 1.24.6

require github.com/gin-gonic/gin v1.9.1
EOF

cat > device-service/config.yml << 'EOF'
server:
  port: 8001

mysql:
  host: "127.0.0.1"
  port: 3306
  user: "comm_user"
  password: "comm123456"
  database: "comm_platform"

redis:
  host: "127.0.0.1"
  port: 6379
  password: ""
  db: 0

nats:
  url: "nats://127.0.0.1:4222"
EOF

cat > device-service/controller/device_controller.go << 'EOF'
package controller

import (
    "github.com/gin-gonic/gin"
)

type DeviceController struct{}

func NewDeviceController() *DeviceController {
    return &DeviceController{}
}

func (d *DeviceController) GetDevices(c *gin.Context) {
    c.JSON(200, gin.H{"devices": []string{"device1", "device2"}})
}
EOF

cat > device-service/model/device.go << 'EOF'
package model

type Device struct {
    ID       uint   `json:"id"`
    Name     string `json:"name"`
    Status   string `json:"status"`
    Location string `json:"location"`
}
EOF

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

echo "=== Transferring call-service ==="
mkdir -p call-service/{controller,model,router}
cat > call-service/main.go << 'EOF'
package main

import (
    "call-service/controller"
    "call-service/router"
    "log"
    "github.com/gin-gonic/gin"
)

func main() {
    r := gin.Default()
    router.SetupRouter(r)
    log.Println("Call service starting on port 8002")
    r.Run(":8002")
}
EOF

cat > call-service/go.mod << 'EOF'
module call-service

go 1.24.6

require github.com/gin-gonic/gin v1.9.1
EOF

cat > call-service/config.yml << 'EOF'
server:
  port: 8002

mysql:
  host: "127.0.0.1"
  port: 3306
  user: "comm_user"
  password: "comm123456"
  database: "comm_platform"

redis:
  host: "127.0.0.1"
  port: 6379
  password: ""
  db: 0

nats:
  url: "nats://127.0.0.1:4222"
EOF

cat > call-service/controller/call_controller.go << 'EOF'
package controller

import (
    "github.com/gin-gonic/gin"
)

type CallController struct{}

func NewCallController() *CallController {
    return &CallController{}
}

func (c *CallController) GetCalls(c *gin.Context) {
    c.JSON(200, gin.H{"calls": []string{"call1", "call2"}})
}
EOF

cat > call-service/model/call.go << 'EOF'
package model

type Call struct {
    ID        uint   `json:"id"`
    Caller    string `json:"caller"`
    Receiver  string `json:"receiver"`
    Status    string `json:"status"`
    StartTime string `json:"start_time"`
}
EOF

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

echo "=== Transferring record-service ==="
mkdir -p record-service/{controller,model,router}
cat > record-service/main.go << 'EOF'
package main

import (
    "record-service/controller"
    "record-service/router"
    "log"
    "github.com/gin-gonic/gin"
)

func main() {
    r := gin.Default()
    router.SetupRouter(r)
    log.Println("Record service starting on port 8003")
    r.Run(":8003")
}
EOF

cat > record-service/go.mod << 'EOF'
module record-service

go 1.24.6

require github.com/gin-gonic/gin v1.9.1
EOF

cat > record-service/config.yml << 'EOF'
server:
  port: 8003

mysql:
  host: "127.0.0.1"
  port: 3306
  user: "comm_user"
  password: "comm123456"
  database: "comm_platform"

redis:
  host: "127.0.0.1"
  port: 6379
  password: ""
  db: 0

nats:
  url: "nats://127.0.0.1:4222"
EOF

cat > record-service/controller/record_controller.go << 'EOF'
package controller

import (
    "github.com/gin-gonic/gin"
)

type RecordController struct{}

func NewRecordController() *RecordController {
    return &RecordController{}
}

func (r *RecordController) GetRecords(c *gin.Context) {
    c.JSON(200, gin.H{"records": []string{"record1", "record2"}})
}
EOF

cat > record-service/model/record.go << 'EOF'
package model

type Record struct {
    ID        uint   `json:"id"`
    Type      string `json:"type"`
    Duration  int    `json:"duration"`
    FilePath  string `json:"file_path"`
    CreatedAt string `json:"created_at"`
}
EOF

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

echo "=== Transferring alarm-service ==="
mkdir -p alarm-service/{controller,model,router}
cat > alarm-service/main.go << 'EOF'
package main

import (
    "alarm-service/controller"
    "alarm-service/router"
    "log"
    "github.com/gin-gonic/gin"
)

func main() {
    r := gin.Default()
    router.SetupRouter(r)
    log.Println("Alarm service starting on port 8004")
    r.Run(":8004")
}
EOF

cat > alarm-service/go.mod << 'EOF'
module alarm-service

go 1.24.6

require github.com/gin-gonic/gin v1.9.1
EOF

cat > alarm-service/config.yml << 'EOF'
server:
  port: 8004

mysql:
  host: "127.0.0.1"
  port: 3306
  user: "comm_user"
  password: "comm123456"
  database: "comm_platform"

redis:
  host: "127.0.0.1"
  port: 6379
  password: ""
  db: 0

nats:
  url: "nats://127.0.0.1:4222"
EOF

cat > alarm-service/controller/alarm_controller.go << 'EOF'
package controller

import (
    "github.com/gin-gonic/gin"
)

type AlarmController struct{}

func NewAlarmController() *AlarmController {
    return &AlarmController{}
}

func (a *AlarmController) GetAlarms(c *gin.Context) {
    c.JSON(200, gin.H{"alarms": []string{"alarm1", "alarm2"}})
}
EOF

cat > alarm-service/model/alarm.go << 'EOF'
package model

type Alarm struct {
    ID          uint   `json:"id"`
    Type        string `json:"type"`
    Level       string `json:"level"`
    Message     string `json:"message"`
    Status      string `json:"status"`
    CreatedAt   string `json:"created_at"`
}
EOF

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

echo "=== All service files transferred ==="
ls -la /root/comm-platform/services/