package database

import (
    "fmt"
    "log"
    "time"

    "comm-platform/pkg/config"
    "comm-platform/model"

    "gorm.io/driver/mysql"
    "gorm.io/gorm"
    "gorm.io/gorm/logger"
)

var DB *gorm.DB

func InitDB(cfg config.MySQLConfig) *gorm.DB {
    dsn := fmt.Sprintf("%s:%s@tcp(%s:%d)/%s?charset=utf8mb4&parseTime=True&loc=Local",
        cfg.User,
        cfg.Password,
        cfg.Host,
        cfg.Port,
        cfg.Database,
    )

    db, err := gorm.Open(mysql.Open(dsn), &gorm.Config{
        Logger: logger.Default.LogMode(logger.Info),
        NowFunc: func() time.Time {
            return time.Now()
        },
    })

    if err != nil {
        log.Fatalf("Failed to connect to database: %v", err)
    }

    sqlDB, err := db.DB()
    if err != nil {
        log.Fatalf("Failed to get database instance: %v", err)
    }

    sqlDB.SetMaxIdleConns(10)
    sqlDB.SetMaxOpenConns(100)
    sqlDB.SetConnMaxLifetime(time.Hour)

    DB = db

    autoMigrate()

    log.Println("Database connected successfully")
    return db
}

func autoMigrate() {
    err := DB.AutoMigrate(
        &model.User{},
        &model.Role{},
        &model.Permission{},
        &model.UserRole{},
        &model.RolePermission{},
        &model.OperationLog{},
    )

    if err != nil {
        log.Printf("Failed to auto migrate: %v", err)
    } else {
        log.Println("Database migration completed")
    }
}

func CloseDB(db *gorm.DB) {
    sqlDB, err := db.DB()
    if err != nil {
        return
    }
    sqlDB.Close()
}
