package controller

import (
    "comm-platform/model"
    "comm-platform/pkg/database"
    "comm-platform/pkg/middleware"
    "comm-platform/pkg/response"
    "net/http"
    "time"

    "github.com/gin-gonic/gin"
)

type AuthController struct{}

func NewAuthController() *AuthController {
    return &AuthController{}
}

func (c *AuthController) Login(ctx *gin.Context) {
    var req struct {
        Username string `json:"username" binding:"required"`
        Password string `json:"password" binding:"required"`
    }

    if err := ctx.ShouldBindJSON(&req); err != nil {
        response.Error(ctx, http.StatusBadRequest, "参数错误")
        return
    }

    var user model.User
    if err := database.DB.Where("username = ?", req.Username).First(&user).Error; err != nil {
        response.Error(ctx, http.StatusUnauthorized, "用户名或密码错误")
        return
    }

    if !verifyPassword(req.Password, user.Password) {
        response.Error(ctx, http.StatusUnauthorized, "用户名或密码错误")
        return
    }

    token, err := middleware.GenerateToken(user.ID, user.Username)
    if err != nil {
        response.Error(ctx, http.StatusInternalServerError, "生成token失败")
        return
    }

    now := time.Now()
    user.LastLoginAt = &now
    database.DB.Save(&user)

    response.Success(ctx, gin.H{
        "token": token,
        "user":  user,
    })
}

func verifyPassword(inputPassword, storedPassword string) bool {
    return inputPassword == storedPassword
}
