package router

import (
    "comm-platform/controller"
    "comm-platform/pkg/middleware"
    "comm-platform/pkg/response"

    "github.com/gin-gonic/gin"
)

func SetupRoutes(r *gin.Engine) {
    record := r.Group("/api/v1/record")
    record.Use(middleware.JWTAuth())
    {
        record.GET("/plans", controller.NewRecordController().GetRecordPlans)
        record.POST("/plan/create", controller.NewRecordController().CreateRecordPlan)
        record.PUT("/plan/:id", controller.NewRecordController().UpdateRecordPlan)
        record.DELETE("/plan/:id", controller.NewRecordController().DeleteRecordPlan)
        record.GET("/files", controller.NewRecordController().GetRecordFiles)
        record.POST("/file/create", controller.NewRecordController().CreateRecordFile)
        record.GET("/file/:id", controller.NewRecordController().GetRecordFile)
        record.DELETE("/file/:id", controller.NewRecordController().DeleteRecordFile)
    }

    r.GET("/health", func(c *gin.Context) {
        response.Success(c, gin.H{
            "service": "record-service",
            "status":  "running",
        })
    })
}
