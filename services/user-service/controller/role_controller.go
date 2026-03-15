package controller

import (
    "comm-platform/model"
    "comm-platform/pkg/database"
    "comm-platform/pkg/response"
    "net/http"
    "strconv"

    "github.com/gin-gonic/gin"
)

type RoleController struct{}

func NewRoleController() *RoleController {
    return &RoleController{}
}

func (c *RoleController) GetRoles(ctx *gin.Context) {
    page, _ := strconv.Atoi(ctx.DefaultQuery("page", "1"))
    pageSize, _ := strconv.Atoi(ctx.DefaultQuery("page_size", "10"))

    var roles []model.Role
    var total int64

    if err := database.DB.Model(&model.Role{}).Count(&total).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "查询失败")
        return
    }

    if err := database.DB.Offset((page - 1) * pageSize).Limit(pageSize).Find(&roles).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "查询失败")
        return
    }

    response.PageSuccess(ctx, roles, total, page, pageSize)
}

func (c *RoleController) CreateRole(ctx *gin.Context) {
    var role model.Role
    if err := ctx.ShouldBindJSON(&role); err != nil {
        response.Error(ctx, http.StatusBadRequest, "参数错误")
        return
    }

    if err := database.DB.Create(&role).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "创建失败")
        return
    }

    response.Success(ctx, role)
}

func (c *RoleController) UpdateRole(ctx *gin.Context) {
    id := ctx.Param("id")

    var role model.Role
    if err := database.DB.First(&role, id).Error; err != nil {
        response.Error(ctx, http.StatusNotFound, "角色不存在")
        return
    }

    if err := ctx.ShouldBindJSON(&role); err != nil {
        response.Error(ctx, http.StatusBadRequest, "参数错误")
        return
    }

    if err := database.DB.Save(&role).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "更新失败")
        return
    }

    response.Success(ctx, role)
}

func (c *RoleController) DeleteRole(ctx *gin.Context) {
    id := ctx.Param("id")

    if err := database.DB.Delete(&model.Role{}, id).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "删除失败")
        return
    }

    response.Success(ctx, nil)
}
