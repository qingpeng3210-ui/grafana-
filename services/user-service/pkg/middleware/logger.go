package middleware

import (
    "log"
    "time"

    "github.com/gin-gonic/gin"
)

func Logger() gin.HandlerFunc {
    return func(c *gin.Context) {
        start := time.Now()
        path := c.Request.URL.Path
        query := c.Request.URL.RawQuery

        c.Next()

        end := time.Now()
        latency := end.Sub(start)

        log.Printf("[%s] %s %s %d %v",
            c.Request.Method,
            path,
            query,
            c.Writer.Status(),
            latency,
        )
    }
}

func Recovery() gin.HandlerFunc {
    return func(c *gin.Context) {
        defer func() {
            if err := recover(); err != nil {
                log.Printf("Panic recovered: %v", err)
                c.JSON(500, gin.H{
                    "code":    500,
                    "message": "服务器内部错误",
                })
            }
        }()
        c.Next()
    }
}

func BindError(c *gin.Context, err error) bool {
    if err != nil {
        log.Printf("Bind error: %v", err)
        c.JSON(400, gin.H{
            "code":    400,
            "message": "参数错误",
        })
        return false
    }
    return true
}
