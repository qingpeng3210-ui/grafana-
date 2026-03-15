package router

import (
    "comm-platform/controller"
    "comm-platform/pkg/middleware"
    "comm-platform/pkg/response"

    "github.com/gin-gonic/gin"
)

func SetupRoutes(r *gin.Engine) {
    call := r.Group("/api/v1/call")
    call.Use(middleware.JWTAuth())
    {
        call.POST("/make", controller.NewCallController().MakeCall)
        call.POST("/hangup/:id", controller.NewCallController().HangupCall)
        call.GET("/records", controller.NewCallController().GetCallRecords)
        call.POST("/conference/create", controller.NewCallController().CreateConference)
        call.GET("/conferences", controller.NewCallController().GetConferences)
        call.POST("/conference/join", controller.NewCallController().JoinConference)
        call.POST("/conference/leave/:id", controller.NewCallController().LeaveConference)
        call.GET("/conference/members", controller.NewCallController().GetConferenceMembers)
    }

    r.GET("/health", func(c *gin.Context) {
        response.Success(c, gin.H{
            "service": "call-service",
            "status":  "running",
        })
    })
}
