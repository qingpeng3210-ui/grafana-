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

type DeviceController struct{}

func NewDeviceController() *DeviceController {
    return &DeviceController{}
}

func (c *DeviceController) GetSipDevices(ctx *gin.Context) {
    page, _ := strconv.Atoi(ctx.DefaultQuery("page", "1"))
    pageSize, _ := strconv.Atoi(ctx.DefaultQuery("page_size", "10"))

    var devices []model.SipDevice
    var total int64

    if err := database.DB.Model(&model.SipDevice{}).Count(&total).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "查询失败")
        return
    }

    if err := database.DB.Offset((page - 1) * pageSize).Limit(pageSize).Find(&devices).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "查询失败")
        return
    }

    response.PageSuccess(ctx, devices, total, page, pageSize)
}

func (c *DeviceController) GetSipDevice(ctx *gin.Context) {
    id := ctx.Param("id")

    var device model.SipDevice
    if err := database.DB.First(&device, id).Error; err != nil {
        response.Error(ctx, http.StatusNotFound, "设备不存在")
        return
    }

    response.Success(ctx, device)
}

func (c *DeviceController) CreateSipDevice(ctx *gin.Context) {
    var device model.SipDevice
    if err := ctx.ShouldBindJSON(&device); err != nil {
        response.Error(ctx, http.StatusBadRequest, "参数错误")
        return
    }

    device.CreatedAt = time.Now()
    device.UpdatedAt = time.Now()

    if err := database.DB.Create(&device).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "创建失败")
        return
    }

    response.Success(ctx, device)
}

func (c *DeviceController) UpdateSipDevice(ctx *gin.Context) {
    id := ctx.Param("id")

    var device model.SipDevice
    if err := database.DB.First(&device, id).Error; err != nil {
        response.Error(ctx, http.StatusNotFound, "设备不存在")
        return
    }

    if err := ctx.ShouldBindJSON(&device); err != nil {
        response.Error(ctx, http.StatusBadRequest, "参数错误")
        return
    }

    device.UpdatedAt = time.Now()

    if err := database.DB.Save(&device).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "更新失败")
        return
    }

    response.Success(ctx, device)
}

func (c *DeviceController) DeleteSipDevice(ctx *gin.Context) {
    id := ctx.Param("id")

    if err := database.DB.Delete(&model.SipDevice{}, id).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "删除失败")
        return
    }

    response.Success(ctx, nil)
}

func (c *DeviceController) GetGBDevices(ctx *gin.Context) {
    page, _ := strconv.Atoi(ctx.DefaultQuery("page", "1"))
    pageSize, _ := strconv.Atoi(ctx.DefaultQuery("page_size", "10"))

    var devices []model.GB28181Device
    var total int64

    if err := database.DB.Model(&model.GB28181Device{}).Count(&total).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "查询失败")
        return
    }

    if err := database.DB.Offset((page - 1) * pageSize).Limit(pageSize).Find(&devices).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "查询失败")
        return
    }

    response.PageSuccess(ctx, devices, total, page, pageSize)
}

func (c *DeviceController) CreateGBDevice(ctx *gin.Context) {
    var device model.GB28181Device
    if err := ctx.ShouldBindJSON(&device); err != nil {
        response.Error(ctx, http.StatusBadRequest, "参数错误")
        return
    }

    device.CreatedAt = time.Now()
    device.UpdatedAt = time.Now()

    if err := database.DB.Create(&device).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "创建失败")
        return
    }

    response.Success(ctx, device)
}

func (c *DeviceController) UpdateGBDevice(ctx *gin.Context) {
    id := ctx.Param("id")

    var device model.GB28181Device
    if err := database.DB.First(&device, id).Error; err != nil {
        response.Error(ctx, http.StatusNotFound, "设备不存在")
        return
    }

    if err := ctx.ShouldBindJSON(&device); err != nil {
        response.Error(ctx, http.StatusBadRequest, "参数错误")
        return
    }

    device.UpdatedAt = time.Now()

    if err := database.DB.Save(&device).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "更新失败")
        return
    }

    response.Success(ctx, device)
}

func (c *DeviceController) DeleteGBDevice(ctx *gin.Context) {
    id := ctx.Param("id")

    if err := database.DB.Delete(&model.GB28181Device{}, id).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "删除失败")
        return
    }

    response.Success(ctx, nil)
}

func (c *DeviceController) GetGBChannels(ctx *gin.Context) {
    deviceID := ctx.Query("device_id")
    
    var channels []model.GB28181Channel
    if err := database.DB.Where("device_id = ?", deviceID).Find(&channels).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "查询失败")
        return
    }

    response.Success(ctx, channels)
}
