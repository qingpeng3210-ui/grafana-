package model

import (
    "time"
    "gorm.io/gorm"
)

type SipDevice struct {
    ID           uint      `json:"id" gorm:"primaryKey"`
    DeviceName   string    `json:"device_name" gorm:"size:100;not null"`
    SipNumber    string    `json:"sip_number" gorm:"uniqueIndex;size:50;not null"`
    SipPassword  string    `json:"sip_password" gorm:"size:100"`
    IPAddress    string    `json:"ip_address" gorm:"size:50"`
    Port         int       `json:"port" gorm:"default:5060"`
    Status       int8      `json:"status" gorm:"default:0"`
    LastHeartbeat *time.Time `json:"last_heartbeat"`
    CreatedAt    time.Time `json:"created_at"`
    UpdatedAt    time.Time `json:"updated_at"`
}

type GB28181Device struct {
    ID          uint      `json:"id" gorm:"primaryKey"`
    DeviceID    string    `json:"device_id" gorm:"uniqueIndex;size:50;not null"`
    DeviceName  string    `json:"device_name" gorm:"size:100;not null"`
    Manufacturer string    `json:"manufacturer" gorm:"size:100"`
    Model       string    `json:"model" gorm:"size:100"`
    IPAddress   string    `json:"ip_address" gorm:"size:50"`
    Port        int       `json:"port" gorm:"default:37200"`
    Username    string    `json:"username" gorm:"size:50"`
    Password    string    `json:"password" gorm:"size:100"`
    Status      int8      `json:"status" gorm:"default:0"`
    LastHeartbeat *time.Time `json:"last_heartbeat"`
    CreatedAt   time.Time `json:"created_at"`
    UpdatedAt   time.Time `json:"updated_at"`
}

type GB28181Channel struct {
    ID          uint      `json:"id" gorm:"primaryKey"`
    ChannelID   string    `json:"channel_id" gorm:"uniqueIndex;size:50;not null"`
    DeviceID    string    `json:"device_id" gorm:"size:50;not null"`
    ChannelName string    `json:"channel_name" gorm:"size:100"`
    ChannelType int8      `json:"channel_type" gorm:"default:0"`
    Status      int8      `json:"status" gorm:"default:0"`
    CreatedAt   time.Time `json:"created_at"`
    UpdatedAt   time.Time `json:"updated_at"`
}
