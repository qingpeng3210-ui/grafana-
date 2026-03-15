package router

import (
    "comm-platform/controller"
    "comm-platform/pkg/middleware"
    "comm-platform/pkg/response"

    "github.com/gin-gonic/gin"
)

func SetupRoutes(r *gin.Engine) {
    device := r.Group("/api/v1/device")
    device.Use(middleware.JWTAuth())
    {
        device.GET("/sip/list", controller.NewDeviceController().GetSipDevices)
        device.GET("/sip/:id", controller.NewDeviceController().GetSipDevice)
        device.POST("/sip/create", controller.NewDeviceController().CreateSipDevice)
        device.PUT("/sip/:id", controller.NewDeviceController().UpdateSipDevice)
        device.DELETE("/sip/:id", controller.NewDeviceController().DeleteSipDevice)
        device.GET("/gb/list", controller.NewDeviceController().GetGBDevices)
        device.POST("/gb/create", controller.NewDeviceController().CreateGBDevice)
        device.PUT("/gb/:id", controller.NewDeviceController().UpdateGBDevice)
        device.DELETE("/gb/:id", controller.NewDeviceController().DeleteGBDevice)
        device.GET("/gb/channels", controller.NewDeviceController().GetGBChannels)
    }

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
            "service": "device-service",
            "status":  "running",
        })
    })
}
