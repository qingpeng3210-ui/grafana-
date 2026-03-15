#!/bin/bash

echo "=== Fixing all service main.go files ==="

cd /root/comm-platform/services

echo "=== Fixing device-service main.go ==="
cat > device-service/main.go << 'EOF'
package main

import (
    "device-service/controller"
    "device-service/router"
    "log"
    "github.com/gin-gonic/gin"
)

func main() {
    r := gin.Default()
    router.SetupRouter(r)
    log.Println("Device service starting on port 8001")
    r.Run(":8001")
}
EOF

echo "=== Fixing call-service main.go ==="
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

echo "=== Fixing record-service main.go ==="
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

echo "=== Fixing alarm-service main.go ==="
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

echo "=== Killing existing services ==="
pkill -f "go run main.go"
sleep 3

echo "=== Starting all services ==="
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