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
