package controller

import (
    "comm-platform/model"
    "comm-platform/pkg/database"
    "comm-platform/pkg/response"
    "net/http"
    "strconv"

    "github.com/gin-gonic/gin"
)

type PermissionController struct{}

func NewPermissionController() *PermissionController {
    return &PermissionController{}
}

func (c *PermissionController) GetPermissions(ctx *gin.Context) {
    page, _ := strconv.Atoi(ctx.DefaultQuery("page", "1"))
    pageSize, _ := strconv.Atoi(ctx.DefaultQuery("page_size", "10"))

    var permissions []model.Permission
    var total int64

    if err := database.DB.Model(&model.Permission{}).Count(&total).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "查询失败")
        return
    }

    if err := database.DB.Offset((page - 1) * pageSize).Limit(pageSize).Find(&permissions).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "查询失败")
        return
    }

    response.PageSuccess(ctx, permissions, total, page, pageSize)
}

func (c *PermissionController) CreatePermission(ctx *gin.Context) {
    var permission model.Permission
    if err := ctx.ShouldBindJSON(&permission); err != nil {
        response.Error(ctx, http.StatusBadRequest, "参数错误")
        return
    }

    if err := database.DB.Create(&permission).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "创建失败")
        return
    }

    response.Success(ctx, permission)
}

func (c *PermissionController) UpdatePermission(ctx *gin.Context) {
    id := ctx.Param("id")

    var permission model.Permission
    if err := database.DB.First(&permission, id).Error; err != nil {
        response.Error(ctx, http.StatusNotFound, "权限不存在")
        return
    }

    if err := ctx.ShouldBindJSON(&permission); err != nil {
        response.Error(ctx, http.StatusBadRequest, "参数错误")
        return
    }

    if err := database.DB.Save(&permission).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "更新失败")
        return
    }

    response.Success(ctx, permission)
}

func (c *PermissionController) DeletePermission(ctx *gin.Context) {
    id := ctx.Param("id")

    if err := database.DB.Delete(&model.Permission{}, id).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "删除失败")
        return
    }

    response.Success(ctx, nil)
}
