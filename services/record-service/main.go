package main

import (
    "comm-platform/pkg/config"
    "comm-platform/pkg/database"
    "comm-platform/pkg/middleware"
    "comm-platform/router"
    "log"

    "github.com/gin-gonic/gin"
)

func main() {
    cfg := config.LoadConfig()

    db := database.InitDB(cfg.MySQL)
    defer database.CloseDB(db)

    r := gin.Default()

    r.Use(middleware.CORS())
    r.Use(middleware.Logger())
    r.Use(middleware.Recovery())

    router.SetupRoutes(r)

    log.Printf("Record Service starting on port %s", cfg.Server.Port)
    if err := r.Run(":" + cfg.Server.Port); err != nil {
        log.Fatalf("Failed to start server: %v", err)
    }
}
