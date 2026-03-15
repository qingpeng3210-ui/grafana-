package model

import (
    "time"
    "gorm.io/gorm"
)

type CallRecord struct {
    ID           uint      `json:"id" gorm:"primaryKey"`
    CallerNumber string    `json:"caller_number" gorm:"size:50;not null"`
    CalleeNumber string    `json:"callee_number" gorm:"size:50;not null"`
    CallType     int8      `json:"call_type" gorm:"not null"`
    StartTime    time.Time `json:"start_time" gorm:"not null"`
    EndTime      *time.Time `json:"end_time"`
    Duration     int       `json:"duration" gorm:"default:0"`
    Status       int8      `json:"status" gorm:"not null"`
    RecordFile   string    `json:"record_file" gorm:"size:255"`
    CreatedAt    time.Time `json:"created_at"`
}

type Conference struct {
    ID              uint      `json:"id" gorm:"primaryKey"`
    ConferenceName  string    `json:"conference_name" gorm:"size:100;not null"`
    ConferenceNumber string    `json:"conference_number" gorm:"uniqueIndex;size:50;not null"`
    CreateUserID    uint      `json:"create_user_id" gorm:"not null"`
    StartTime       time.Time `json:"start_time" gorm:"not null"`
    EndTime         *time.Time `json:"end_time"`
    Status          int8      `json:"status" gorm:"default:0"`
    CreatedAt       time.Time `json:"created_at"`
}

type ConferenceMember struct {
    ID          uint      `json:"id" gorm:"primaryKey"`
    ConferenceID uint      `json:"conference_id" gorm:"not null"`
    MemberNumber string    `json:"member_number" gorm:"size:50;not null"`
    MemberName  string    `json:"member_name" gorm:"size:100"`
    JoinTime    time.Time `json:"join_time" gorm:"not null"`
    LeaveTime   *time.Time `json:"leave_time"`
    CreatedAt   time.Time `json:"created_at"`
}
