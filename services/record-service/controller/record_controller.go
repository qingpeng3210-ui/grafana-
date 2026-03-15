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

type RecordController struct{}

func NewRecordController() *RecordController {
    return &RecordController{}
}

func (c *RecordController) GetRecordPlans(ctx *gin.Context) {
    page, _ := strconv.Atoi(ctx.DefaultQuery("page", "1"))
    pageSize, _ := strconv.Atoi(ctx.DefaultQuery("page_size", "10"))

    var plans []model.RecordPlan
    var total int64

    if err := database.DB.Model(&model.RecordPlan{}).Count(&total).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "查询失败")
        return
    }

    if err := database.DB.Offset((page - 1) * pageSize).Limit(pageSize).Find(&plans).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "查询失败")
        return
    }

    response.PageSuccess(ctx, plans, total, page, pageSize)
}

func (c *RecordController) CreateRecordPlan(ctx *gin.Context) {
    var plan model.RecordPlan
    if err := ctx.ShouldBindJSON(&plan); err != nil {
        response.Error(ctx, http.StatusBadRequest, "参数错误")
        return
    }

    plan.CreatedAt = time.Now()
    plan.UpdatedAt = time.Now()

    if err := database.DB.Create(&plan).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "创建失败")
        return
    }

    response.Success(ctx, plan)
}

func (c *RecordController) UpdateRecordPlan(ctx *gin.Context) {
    id := ctx.Param("id")

    var plan model.RecordPlan
    if err := database.DB.First(&plan, id).Error; err != nil {
        response.Error(ctx, http.StatusNotFound, "录像计划不存在")
        return
    }

    if err := ctx.ShouldBindJSON(&plan); err != nil {
        response.Error(ctx, http.StatusBadRequest, "参数错误")
        return
    }

    plan.UpdatedAt = time.Now()

    if err := database.DB.Save(&plan).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "更新失败")
        return
    }

    response.Success(ctx, plan)
}

func (c *RecordController) DeleteRecordPlan(ctx *gin.Context) {
    id := ctx.Param("id")

    if err := database.DB.Delete(&model.RecordPlan{}, id).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "删除失败")
        return
    }

    response.Success(ctx, nil)
}

func (c *RecordController) GetRecordFiles(ctx *gin.Context) {
    page, _ := strconv.Atoi(ctx.DefaultQuery("page", "1"))
    pageSize, _ := strconv.Atoi(ctx.DefaultQuery("page_size", "10"))
    channelID := ctx.Query("channel_id")

    var files []model.RecordFile
    var total int64

    query := database.DB.Model(&model.RecordFile{})
    if channelID != "" {
        query = query.Where("channel_id = ?", channelID)
    }

    if err := query.Count(&total).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "查询失败")
        return
    }

    if err := query.Order("start_time DESC").Offset((page - 1) * pageSize).Limit(pageSize).Find(&files).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "查询失败")
        return
    }

    response.PageSuccess(ctx, files, total, page, pageSize)
}

func (c *RecordController) CreateRecordFile(ctx *gin.Context) {
    var file model.RecordFile
    if err := ctx.ShouldBindJSON(&file); err != nil {
        response.Error(ctx, http.StatusBadRequest, "参数错误")
        return
    }

    file.CreatedAt = time.Now()

    if err := database.DB.Create(&file).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "创建失败")
        return
    }

    response.Success(ctx, file)
}

func (c *RecordController) GetRecordFile(ctx *gin.Context) {
    id := ctx.Param("id")

    var file model.RecordFile
    if err := database.DB.First(&file, id).Error; err != nil {
        response.Error(ctx, http.StatusNotFound, "录像文件不存在")
        return
    }

    response.Success(ctx, file)
}

func (c *RecordController) DeleteRecordFile(ctx *gin.Context) {
    id := ctx.Param("id")

    if err := database.DB.Delete(&model.RecordFile{}, id).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "删除失败")
        return
    }

    response.Success(ctx, nil)
}
