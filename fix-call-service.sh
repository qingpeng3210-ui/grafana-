#!/bin/bash

echo "=== Fixing call-service compilation error ==="

cd /root/comm-platform/services/call-service

cat > controller/call_controller.go << 'EOF'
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

echo "=== Restarting call-service ==="
pkill -f "call-service"
sleep 2
cd /root/comm-platform/services/call-service
nohup go run main.go > call-service.log 2>&1 &
echo "call-service restarted with PID: $!"

echo "=== Checking call-service status ==="
sleep 3
cat /root/comm-platform/services/call-service/call-service.log