#!/bin/bash

# 通信平台部署脚本
# 用于在远程主机上部署通信平台

set -e

# 配置变量
REMOTE_HOST="192.168.100.229"
REMOTE_USER="commuser"
REMOTE_DIR="/opt/comm-platform"
LOCAL_DIR="d:/360/claude2/keneuc-uam/install-docker/comm-platform"

echo "========================================="
echo "通信平台远程部署脚本"
echo "========================================="
echo "目标主机: $REMOTE_HOST"
echo "部署目录: $REMOTE_DIR"
echo "========================================="

# 检查SSH连接
echo "检查SSH连接..."
if ! ssh -o ConnectTimeout=5 $REMOTE_USER@$REMOTE_HOST "echo 'SSH连接成功'"; then
    echo "SSH连接失败，请检查网络和SSH配置"
    exit 1
fi

# 检查远程主机环境
echo "检查远程主机环境..."
ssh $REMOTE_USER@$REMOTE_HOST << 'ENDSSH'
    echo "操作系统信息:"
    cat /etc/os-release | grep -E "^(NAME|VERSION)="
    echo ""
    echo "Docker版本:"
    docker --version || echo "Docker未安装"
    echo ""
    echo "Docker Compose版本:"
    docker-compose --version || echo "Docker Compose未安装"
    echo ""
    echo "磁盘使用情况:"
    df -h | grep -E "^/dev/"
    echo ""
    echo "内存使用情况:"
    free -h
ENDSSH

# 压缩项目文件
echo "压缩项目文件..."
cd $(dirname $LOCAL_DIR)
tar -czf comm-platform.tar.gz comm-platform
echo "项目文件压缩完成: comm-platform.tar.gz"

# 传输项目文件
echo "传输项目文件到远程主机..."
scp comm-platform.tar.gz $REMOTE_USER@$REMOTE_HOST:/tmp/
echo "文件传输完成"

# 在远程主机上解压和部署
echo "在远程主机上部署..."
ssh $REMOTE_USER@$REMOTE_HOST << 'ENDSSH'
    # 进入部署目录
    cd /opt
    
    # 备份现有部署（如果存在）
    if [ -d "comm-platform" ]; then
        echo "备份现有部署..."
        mv comm-platform comm-platform.backup.$(date +%Y%m%d_%H%M%S)
    fi
    
    # 解压项目文件
    echo "解压项目文件..."
    tar -xzf /tmp/comm-platform.tar.gz -C /opt/
    
    # 设置权限
    echo "设置文件权限..."
    chmod +x /opt/comm-platform/deploy/scripts/*.sh
    
    # 创建必要的目录
    mkdir -p /opt/comm-platform/deploy/mysql/data
    mkdir -p /opt/comm-platform/deploy/mysql/conf
    mkdir -p /opt/comm-platform/deploy/redis/data
    mkdir -p /opt/comm-platform/deploy/freeswitch/recordings
    mkdir -p /opt/comm-platform/deploy/freeswitch/storage
    mkdir -p /opt/comm-platform/deploy/zlmediakit/data
    mkdir -p /opt/comm-platform/deploy/minio/data
    
    echo "项目文件部署完成"
ENDSSH

# 清理本地压缩文件
echo "清理本地压缩文件..."
rm -f comm-platform.tar.gz

echo "========================================="
echo "部署文件传输完成！"
echo "========================================="
echo "下一步: 启动基础服务"
echo "运行命令: bash deploy/scripts/start_services.sh"
echo "========================================="