package model

import (
    "time"
    "gorm.io/gorm"
)

type RecordPlan struct {
    ID          uint      `json:"id" gorm:"primaryKey"`
    PlanName    string    `json:"plan_name" gorm:"size:100;not null"`
    ChannelID   string    `json:"channel_id" gorm:"size:50;not null"`
    RecordType  int8      `json:"record_type" gorm:"not null"`
    StartTime   string    `json:"start_time" gorm:"size:8;not null"`
    EndTime     string    `json:"end_time" gorm:"size:8;not null"`
    WeekDays    string    `json:"week_days" gorm:"size:20"`
    Status      int8      `json:"status" gorm:"default:1"`
    CreatedAt   time.Time `json:"created_at"`
    UpdatedAt   time.Time `json:"updated_at"`
}

type RecordFile struct {
    ID          uint      `json:"id" gorm:"primaryKey"`
    ChannelID   string    `json:"channel_id" gorm:"size:50;not null"`
    FileName    string    `json:"file_name" gorm:"size:255;not null"`
    FilePath    string    `json:"file_path" gorm:"size:500;not null"`
    FileSize    int64     `json:"file_size" gorm:"default:0"`
    StartTime   time.Time `json:"start_time" gorm:"not null"`
    EndTime     time.Time `json:"end_time" gorm:"not null"`
    Duration    int       `json:"duration" gorm:"default:0"`
    FileType    string    `json:"file_type" gorm:"size:20;default:mp4"`
    CreatedAt   time.Time `json:"created_at"`
}
