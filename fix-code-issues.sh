#!/bin/bash

echo "========================================="
echo "修复远程主机上的代码问题"
echo "========================================="

# 修复model/user.go
echo "修复model/user.go..."
cd /opt/comm-platform/services/user-service/model
cat > user.go << 'EOF'
package model

import (
    "time"
)

type User struct {
    ID           uint      `json:"id" gorm:"primaryKey"`
    Username     string    `json:"username" gorm:"uniqueIndex;size:50;not null"`
    Password     string    `json:"-" gorm:"size:255;not null"`
    RealName     string    `json:"real_name" gorm:"size:50"`
    Phone        string    `json:"phone" gorm:"size:20;index"`
    Email        string    `json:"email" gorm:"size:100;index"`
    Avatar       string    `json:"avatar" gorm:"size:255"`
    Status       int8      `json:"status" gorm:"default:1"`
    LastLoginAt  *time.Time `json:"last_login_at"`
    CreatedAt    time.Time `json:"created_at"`
    UpdatedAt    time.Time `json:"updated_at"`
}

type Role struct {
    ID          uint      `json:"id" gorm:"primaryKey"`
    RoleName    string    `json:"role_name" gorm:"size:50;not null"`
    RoleCode    string    `json:"role_code" gorm:"uniqueIndex;size:50;not null"`
    Description string    `json:"description" gorm:"size:200"`
    Status      int8      `json:"status" gorm:"default:1"`
    CreatedAt   time.Time `json:"created_at"`
    UpdatedAt   time.Time `json:"updated_at"`
}

type Permission struct {
    ID             uint   `json:"id" gorm:"primaryKey"`
    PermissionName string `json:"permission_name" gorm:"size:50;not null"`
    PermissionCode string `json:"permission_code" gorm:"uniqueIndex;size:100;not null"`
    MenuID         *uint  `json:"menu_id"`
    Description     string `json:"description" gorm:"size:200"`
    CreatedAt      time.Time `json:"created_at"`
}

type UserRole struct {
    UserID    uint      `json:"user_id" gorm:"primaryKey"`
    RoleID    uint      `json:"role_id" gorm:"primaryKey"`
    CreatedAt time.Time `json:"created_at"`
}

type RolePermission struct {
    RoleID       uint      `json:"role_id" gorm:"primaryKey"`
    PermissionID uint      `json:"permission_id" gorm:"primaryKey"`
    CreatedAt    time.Time `json:"created_at"`
}

type OperationLog struct {
    ID           uint      `json:"id" gorm:"primaryKey"`
    UserID       *uint     `json:"user_id" gorm:"index"`
    Username     string    `json:"username" gorm:"size:50"`
    Operation    string    `json:"operation" gorm:"size:100;not null"`
    Method       string    `json:"method" gorm:"size:10"`
    URL          string    `json:"url" gorm:"size:255"`
    IPAddress    string    `json:"ip_address" gorm:"size:50"`
    Status       int8      `json:"status" gorm:"default:1"`
    ErrorMessage string    `json:"error_message" gorm:"type:text"`
    CreatedAt    time.Time `json:"created_at" gorm:"index"`
}
EOF

echo "model/user.go修复完成"

# 修复pkg/middleware/logger.go
echo "修复pkg/middleware/logger.go..."
cd /opt/comm-platform/services/user-service/pkg/middleware
cat > logger.go << 'EOF'
package middleware

import (
    "log"
    "time"

    "github.com/gin-gonic/gin"
)

func Logger() gin.HandlerFunc {
    return func(c *gin.Context) {
        start := time.Now()
        path := c.Request.URL.Path
        query := c.Request.URL.RawQuery

        c.Next()

        end := time.Now()
        latency := end.Sub(start)

        log.Printf("[%s] %s | %3d | %s | %s | %s",
            end.Format("2006-01-02 15:04:05"),
            c.Request.Method,
            path,
            latency.Milliseconds(),
            c.Writer.Status(),
            query,
        )
    }
}
EOF

echo "pkg/middleware/logger.go修复完成"

# 修复controller/auth_controller.go
echo "修复controller/auth_controller.go..."
cd /opt/comm-platform/services/user-service/controller
cat > auth_controller.go << 'EOF'
package controller

import (
    "comm-platform/model"
    "comm-platform/pkg/database"
    "comm-platform/pkg/middleware"
    "comm-platform/pkg/response"
    "net/http"
    "time"

    "github.com/gin-gonic/gin"
)

type LoginRequest struct {
    Username string `json:"username" binding:"required"`
    Password string `json:"password" binding:"required"`
}

func Login(c *gin.Context) {
    var req LoginRequest
    if err := c.ShouldBindJSON(&req); err != nil {
        response.Error(c, "参数错误", err.Error())
        return
    }

    var user model.User
    if err := database.DB.Where("username = ?", req.Username).First(&user).Error; err != nil {
        response.Error(c, "登录失败", "用户名或密码错误")
        return
    }

    if user.Password != req.Password {
        response.Error(c, "登录失败", "用户名或密码错误")
        return
    }

    if user.Status != 1 {
        response.Error(c, "登录失败", "用户已被禁用")
        return
    }

    now := time.Now()
    user.LastLoginAt = &now
    database.DB.Save(&user)

    token, err := middleware.GenerateToken(user.ID, user.Username)
    if err != nil {
        response.Error(c, "登录失败", "生成token失败")
        return
    }

    response.Success(c, gin.H{
        "token": token,
        "user": gin.H{
            "id":       user.ID,
            "username": user.Username,
            "real_name": user.RealName,
            "email":    user.Email,
            "phone":    user.Phone,
            "avatar":   user.Avatar,
            "status":   user.Status,
        },
    })
}
EOF

echo "controller/auth_controller.go修复完成"

echo "========================================="
echo "所有代码修复完成！"
echo "========================================="