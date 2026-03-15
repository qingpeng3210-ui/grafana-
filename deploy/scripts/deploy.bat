@echo off
REM 通信平台Windows部署脚本
REM 用于在Windows环境下部署到远程Linux主机

setlocal enabledelayedexpansion

echo =========================================
echo 通信平台远程部署工具
echo =========================================
echo.

REM 配置变量
set REMOTE_HOST=192.168.100.229
set REMOTE_USER=commuser
set LOCAL_DIR=d:\360\claude2\keneuc-uam\install-docker\comm-platform

echo 目标主机: %REMOTE_HOST%
echo 本地目录: %LOCAL_DIR%
echo.

REM 检查SSH连接
echo [1/6] 检查SSH连接...
ssh -o ConnectTimeout=5 %REMOTE_USER%@%REMOTE_HOST% "echo SSH连接成功"
if errorlevel 1 (
    echo SSH连接失败，请检查网络和SSH配置
    pause
    exit /b 1
)
echo.

REM 检查远程主机环境
echo [2/6] 检查远程主机环境...
ssh %REMOTE_USER%@%REMOTE_HOST% "echo 操作系统: && cat /etc/os-release | grep -E '^(NAME|VERSION)=' && echo. && echo Docker版本: && docker --version || echo Docker未安装 && echo. && echo Docker Compose版本: && docker-compose --version || echo Docker Compose未安装"
echo.

REM 安装环境（如果需要）
echo [3/6] 安装环境...
echo 是否需要安装Docker和Docker Compose？(Y/N)
set /p INSTALL_ENV=
if /i "%INSTALL_ENV%"=="Y" (
    echo 上传环境安装脚本...
    scp %LOCAL_DIR%\deploy\scripts\setup_env.sh %REMOTE_USER%@%REMOTE_HOST%:/tmp/
    echo 执行环境安装...
    ssh %REMOTE_USER%@%REMOTE_HOST% "sudo bash /tmp/setup_env.sh"
) else (
    echo 跳过环境安装
)
echo.

REM 传输项目文件
echo [4/6] 传输项目文件...
cd /d %LOCAL_DIR%
echo 压缩项目文件...
powershell -Command "Compress-Archive -Path * -DestinationPath ../comm-platform.zip -Force"
echo 上传项目文件...
scp ../comm-platform.zip %REMOTE_USER%@%REMOTE_HOST%:/tmp/
echo 清理本地压缩文件...
del ../comm-platform.zip
echo.

REM 部署项目
echo [5/6] 部署项目...
ssh %REMOTE_USER%@%REMOTE_HOST% "cd /opt && if exist comm-platform (mv comm-platform comm-platform.backup.%%date:~0,10%%time:~0,2%%time:~3,2%%time:~6,2%%) && echo 备份现有部署) && echo 解压项目文件... && powershell -Command 'Expand-Archive -Path /tmp/comm-platform.zip -DestinationPath /opt/ -Force' && echo 设置文件权限... && chmod +x /opt/comm-platform/deploy/scripts/*.sh && echo 项目部署完成"
echo.

REM 启动服务
echo [6/6] 启动服务...
echo 是否需要启动服务？(Y/N)
set /p START_SERVICES=
if /i "%START_SERVICES%"=="Y" (
    echo 启动服务...
    ssh %REMOTE_USER%@%REMOTE_HOST% "bash /opt/comm-platform/deploy/scripts/start_services.sh"
) else (
    echo 跳过服务启动
    echo 可以手动运行以下命令启动服务:
    echo ssh %REMOTE_USER%@%REMOTE_HOST% "bash /opt/comm-platform/deploy/scripts/start_services.sh"
)
echo.

echo =========================================
echo 部署完成！
echo =========================================
echo.
echo 访问地址:
echo 前端: http://%REMOTE_HOST%
echo 用户服务: http://%REMOTE_HOST%:8001
echo 设备服务: http://%REMOTE_HOST%:8002
echo 通话服务: http://%REMOTE_HOST%:8003
echo 录像服务: http://%REMOTE_HOST%:8004
echo 报警服务: http://%REMOTE_HOST%:8005
echo.
echo 默认登录账号:
echo 用户名: admin
echo 密码: admin123
echo.
echo 常用命令:
echo 检查状态: ssh %REMOTE_USER%@%REMOTE_HOST% "bash /opt/comm-platform/deploy/scripts/check_status.sh"
echo 停止服务: ssh %REMOTE_USER%@%REMOTE_HOST% "bash /opt/comm-platform/deploy/scripts/stop_services.sh"
echo 启动服务: ssh %REMOTE_USER%@%REMOTE_HOST% "bash /opt/comm-platform/deploy/scripts/start_services.sh"
echo =========================================

pause