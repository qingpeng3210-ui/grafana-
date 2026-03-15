#!/bin/bash

echo "========================================="
echo "修复远程主机上的代码错误"
echo "========================================="

# 修复model/user.go - 删除未使用的gorm.io/gorm导入
echo "修复model/user.go..."
cd /opt/comm-platform/services/user-service
sed -i '5d' model/user.go
echo "model/user.go修复完成"

# 修复pkg/middleware/jwt.go - 添加time包导入
echo "修复pkg/middleware/jwt.go..."
cd pkg/middleware
sed -i '3a\\    "time"' jwt.go
echo "pkg/middleware/jwt.go修复完成"

# 修复pkg/middleware/logger.go - 删除未使用的gin/binding导入
echo "修复pkg/middleware/logger.go..."
sed -i '8d' logger.go
echo "pkg/middleware/logger.go修复完成"

# 修复controller/auth_controller.go - 添加middleware和time包导入
echo "修复controller/auth_controller.go..."
cd ../../controller
sed -i '8d' auth_controller.go
sed -i '3a\\    "comm-platform/pkg/middleware"\\n    "time"' auth_controller.go
echo "controller/auth_controller.go修复完成"

echo "========================================="
echo "所有代码错误修复完成！"
echo "========================================="