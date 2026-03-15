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

type CallController struct{}

func NewCallController() *CallController {
    return &CallController{}
}

func (c *CallController) MakeCall(ctx *gin.Context) {
    var req struct {
        CallerNumber string `json:"caller_number" binding:"required"`
        CalleeNumber string `json:"callee_number" binding:"required"`
    }

    if err := ctx.ShouldBindJSON(&req); err != nil {
        response.Error(ctx, http.StatusBadRequest, "参数错误")
        return
    }

    record := &model.CallRecord{
        CallerNumber: req.CallerNumber,
        CalleeNumber: req.CalleeNumber,
        CallType:     1,
        StartTime:    time.Now(),
        Status:       0,
    }

    if err := database.DB.Create(record).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "发起通话失败")
        return
    }

    response.Success(ctx, gin.H{
        "call_id":    record.ID,
        "status":     "calling",
        "start_time": record.StartTime,
    })
}

func (c *CallController) HangupCall(ctx *gin.Context) {
    id := ctx.Param("id")

    var record model.CallRecord
    if err := database.DB.First(&record, id).Error; err != nil {
        response.Error(ctx, http.StatusNotFound, "通话记录不存在")
        return
    }

    now := time.Now()
    record.EndTime = &now
    record.Duration = int(now.Sub(record.StartTime).Seconds())
    record.Status = 1

    if err := database.DB.Save(&record).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "挂断通话失败")
        return
    }

    response.Success(ctx, record)
}

func (c *CallController) GetCallRecords(ctx *gin.Context) {
    page, _ := strconv.Atoi(ctx.DefaultQuery("page", "1"))
    pageSize, _ := strconv.Atoi(ctx.DefaultQuery("page_size", "10"))

    var records []model.CallRecord
    var total int64

    if err := database.DB.Model(&model.CallRecord{}).Count(&total).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "查询失败")
        return
    }

    if err := database.DB.Order("start_time DESC").Offset((page - 1) * pageSize).Limit(pageSize).Find(&records).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "查询失败")
        return
    }

    response.PageSuccess(ctx, records, total, page, pageSize)
}

func (c *CallController) CreateConference(ctx *gin.Context) {
    var req struct {
        ConferenceName  string `json:"conference_name" binding:"required"`
        CreateUserID    uint   `json:"create_user_id" binding:"required"`
    }

    if err := ctx.ShouldBindJSON(&req); err != nil {
        response.Error(ctx, http.StatusBadRequest, "参数错误")
        return
    }

    conference := &model.Conference{
        ConferenceName: req.ConferenceName,
        ConferenceNumber: generateConferenceNumber(),
        CreateUserID:    req.CreateUserID,
        StartTime:       time.Now(),
        Status:          0,
    }

    if err := database.DB.Create(conference).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "创建会议失败")
        return
    }

    response.Success(ctx, conference)
}

func (c *CallController) GetConferences(ctx *gin.Context) {
    page, _ := strconv.Atoi(ctx.DefaultQuery("page", "1"))
    pageSize, _ := strconv.Atoi(ctx.DefaultQuery("page_size", "10"))

    var conferences []model.Conference
    var total int64

    if err := database.DB.Model(&model.Conference{}).Count(&total).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "查询失败")
        return
    }

    if err := database.DB.Order("created_at DESC").Offset((page - 1) * pageSize).Limit(pageSize).Find(&conferences).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "查询失败")
        return
    }

    response.PageSuccess(ctx, conferences, total, page, pageSize)
}

func (c *CallController) JoinConference(ctx *gin.Context) {
    var req struct {
        ConferenceID uint   `json:"conference_id" binding:"required"`
        MemberNumber string `json:"member_number" binding:"required"`
        MemberName  string `json:"member_name"`
    }

    if err := ctx.ShouldBindJSON(&req); err != nil {
        response.Error(ctx, http.StatusBadRequest, "参数错误")
        return
    }

    member := &model.ConferenceMember{
        ConferenceID: req.ConferenceID,
        MemberNumber: req.MemberNumber,
        MemberName:  req.MemberName,
        JoinTime:    time.Now(),
    }

    if err := database.DB.Create(member).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "加入会议失败")
        return
    }

    response.Success(ctx, member)
}

func (c *CallController) LeaveConference(ctx *gin.Context) {
    id := ctx.Param("id")

    var member model.ConferenceMember
    if err := database.DB.First(&member, id).Error; err != nil {
        response.Error(ctx, http.StatusNotFound, "会议成员不存在")
        return
    }

    now := time.Now()
    member.LeaveTime = &now

    if err := database.DB.Save(&member).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "离开会议失败")
        return
    }

    response.Success(ctx, member)
}

func (c *CallController) GetConferenceMembers(ctx *gin.Context) {
    conferenceID := ctx.Query("conference_id")

    var members []model.ConferenceMember
    if err := database.DB.Where("conference_id = ?", conferenceID).Find(&members).Error; err != nil {
        response.Error(ctx, http.StatusInternalServerError, "查询失败")
        return
    }

    response.Success(ctx, members)
}

func generateConferenceNumber() string {
    return "8888" + time.Now().Format("1504")
}
