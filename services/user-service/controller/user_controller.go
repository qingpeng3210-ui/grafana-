package controller

import (
    "comm-platform/model"
    "comm-platform/pkg/database"
    "comm-platform/pkg/response"
    "net/http"
    "strconv"
    "time"

    "github.com/gin-gonic/gin"
)

type UserController struct{}

func NewUserController() *UserController {
    return &UserController{}
}

func (c *UserController) GetUsers(ctx *gin.Context) {
    page, _ := strconv.Atoi(ctx.DefaultQuery("page", "1"))
    pageSize, _ := strconv.Atoi(ctx.DefaultQuery("page_size", "10"))

    var users []model.User
    var total int64

    if err := database.DB.Model(&model.User{}).Count(&total).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "查询失败")
        return
    }

    if err := database.DB.Offset((page - 1) * pageSize).Limit(pageSize).Find(&users).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "查询失败")
        return
    }

    response.PageSuccess(ctx, users, total, page, pageSize)
}

func (c *UserController) GetUser(ctx *gin.Context) {
    id := ctx.Param("id")

    var user model.User
    if err := database.DB.First(&user, id).Error; err != nil {
        response.Error(ctx, http.StatusNotFound, "用户不存在")
        return
    }

    response.Success(ctx, user)
}

func (c *UserController) CreateUser(ctx *gin.Context) {
    var user model.User
    if err := ctx.ShouldBindJSON(&user); err != nil {
        response.Error(ctx, http.StatusBadRequest, "参数错误")
        return
    }

    user.CreatedAt = time.Now()
    user.UpdatedAt = time.Now()

    if err := database.DB.Create(&user).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "创建失败")
        return
    }

    response.Success(ctx, user)
}

func (c *UserController) UpdateUser(ctx *gin.Context) {
    id := ctx.Param("id")

    var user model.User
    if err := database.DB.First(&user, id).Error; err != nil {
        response.Error(ctx, http.StatusNotFound, "用户不存在")
        return
    }

    if err := ctx.ShouldBindJSON(&user); err != nil {
        response.Error(ctx, http.StatusBadRequest, "参数错误")
        return
    }

    user.UpdatedAt = time.Now()

    if err := database.DB.Save(&user).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "更新失败")
        return
    }

    response.Success(ctx, user)
}

func (c *UserController) DeleteUser(ctx *gin.Context) {
    id := ctx.Param("id")

    if err := database.DB.Delete(&model.User{}, id).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "删除失败")
        return
    }

    response.Success(ctx, nil)
}

func (c *UserController) GetUserInfo(ctx *gin.Context) {
    userID, exists := ctx.Get("user_id")
    if !exists {
        response.Error(ctx, http.StatusUnauthorized, "未认证")
        return
    }

    var user model.User
    if err := database.DB.First(&user, userID).Error; err != nil {
        response.Error(ctx, http.StatusNotFound, "用户不存在")
        return
    }

    response.Success(ctx, user)
}
