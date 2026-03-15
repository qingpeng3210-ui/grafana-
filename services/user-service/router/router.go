package router

import (
    "comm-platform/controller"
    "comm-platform/pkg/middleware"
    "comm-platform/pkg/response"

    "github.com/gin-gonic/gin"
)

func SetupRoutes(r *gin.Engine) {
    auth := r.Group("/api/v1/auth")
    {
        auth.POST("/login", controller.NewAuthController().Login)
    }

    user := r.Group("/api/v1/user")
    user.Use(middleware.JWTAuth())
    {
        user.GET("/list", controller.NewUserController().GetUsers)
        user.GET("/:id", controller.NewUserController().GetUser)
        user.POST("/create", controller.NewUserController().CreateUser)
        user.PUT("/:id", controller.NewUserController().UpdateUser)
        user.DELETE("/:id", controller.NewUserController().DeleteUser)
        user.GET("/info", controller.NewUserController().GetUserInfo)
    }

    role := r.Group("/api/v1/role")
    role.Use(middleware.JWTAuth())
    {
        role.GET("/list", controller.NewRoleController().GetRoles)
        role.POST("/create", controller.NewRoleController().CreateRole)
        role.PUT("/:id", controller.NewRoleController().UpdateRole)
        role.DELETE("/:id", controller.NewRoleController().DeleteRole)
    }

    permission := r.Group("/api/v1/permission")
    permission.Use(middleware.JWTAuth())
    {
        permission.GET("/list", controller.NewPermissionController().GetPermissions)
        permission.POST("/create", controller.NewPermissionController().CreatePermission)
        permission.PUT("/:id", controller.NewPermissionController().UpdatePermission)
        permission.DELETE("/:id", controller.NewPermissionController().DeletePermission)
    }

    r.GET("/health", func(c *gin.Context) {
        response.Success(c, gin.H{
            "service": "user-service",
            "status":  "running",
        })
    })
}
