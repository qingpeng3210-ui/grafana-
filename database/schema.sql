-- 通信平台数据库初始化脚本
-- 创建数据库
CREATE DATABASE IF NOT EXISTS comm_platform DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE comm_platform;

-- ============================================
-- 用户权限相关表
-- ============================================

-- 用户表
DROP TABLE IF EXISTS `sys_user`;
CREATE TABLE `sys_user` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '用户ID',
    `username` VARCHAR(50) NOT NULL COMMENT '用户名',
    `password` VARCHAR(255) NOT NULL COMMENT '密码',
    `real_name` VARCHAR(50) DEFAULT NULL COMMENT '真实姓名',
    `phone` VARCHAR(20) DEFAULT NULL COMMENT '手机号',
    `email` VARCHAR(100) DEFAULT NULL COMMENT '邮箱',
    `avatar` VARCHAR(255) DEFAULT NULL COMMENT '头像',
    `status` TINYINT DEFAULT 1 COMMENT '状态:0-禁用,1-启用',
    `last_login_time` TIMESTAMP NULL DEFAULT NULL COMMENT '最后登录时间',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_username` (`username`),
    KEY `idx_phone` (`phone`),
    KEY `idx_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户表';

-- 角色表
DROP TABLE IF EXISTS `sys_role`;
CREATE TABLE `sys_role` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '角色ID',
    `role_name` VARCHAR(50) NOT NULL COMMENT '角色名称',
    `role_code` VARCHAR(50) NOT NULL COMMENT '角色编码',
    `description` VARCHAR(200) DEFAULT NULL COMMENT '角色描述',
    `status` TINYINT DEFAULT 1 COMMENT '状态:0-禁用,1-启用',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_role_code` (`role_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='角色表';

-- 权限表
DROP TABLE IF EXISTS `sys_permission`;
CREATE TABLE `sys_permission` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '权限ID',
    `permission_name` VARCHAR(50) NOT NULL COMMENT '权限名称',
    `permission_code` VARCHAR(100) NOT NULL COMMENT '权限编码',
    `menu_id` BIGINT DEFAULT NULL COMMENT '菜单ID',
    `description` VARCHAR(200) DEFAULT NULL COMMENT '权限描述',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_permission_code` (`permission_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='权限表';

-- 用户角色关联表
DROP TABLE IF EXISTS `sys_user_role`;
CREATE TABLE `sys_user_role` (
    `user_id` BIGINT NOT NULL COMMENT '用户ID',
    `role_id` BIGINT NOT NULL COMMENT '角色ID',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`user_id`, `role_id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_role_id` (`role_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户角色关联表';

-- 角色权限关联表
DROP TABLE IF EXISTS `sys_role_permission`;
CREATE TABLE `sys_role_permission` (
    `role_id` BIGINT NOT NULL COMMENT '角色ID',
    `permission_id` BIGINT NOT NULL COMMENT '权限ID',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`role_id`, `permission_id`),
    KEY `idx_role_id` (`role_id`),
    KEY `idx_permission_id` (`permission_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='角色权限关联表';

-- ============================================
-- 设备相关表
-- ============================================

-- SIP设备表
DROP TABLE IF EXISTS `sip_device`;
CREATE TABLE `sip_device` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '设备ID',
    `device_name` VARCHAR(100) NOT NULL COMMENT '设备名称',
    `sip_number` VARCHAR(50) NOT NULL COMMENT 'SIP号码',
    `sip_password` VARCHAR(100) DEFAULT NULL COMMENT 'SIP密码',
    `ip_address` VARCHAR(50) DEFAULT NULL COMMENT 'IP地址',
    `port` INT DEFAULT 5060 COMMENT '端口',
    `status` TINYINT DEFAULT 0 COMMENT '状态:0-离线,1-在线',
    `last_heartbeat` TIMESTAMP NULL DEFAULT NULL COMMENT '最后心跳时间',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_sip_number` (`sip_number`),
    KEY `idx_ip_address` (`ip_address`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='SIP设备表';

-- GB28181设备表
DROP TABLE IF EXISTS `gb28181_device`;
CREATE TABLE `gb28181_device` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '设备ID',
    `device_id` VARCHAR(50) NOT NULL COMMENT '设备ID',
    `device_name` VARCHAR(100) NOT NULL COMMENT '设备名称',
    `manufacturer` VARCHAR(100) DEFAULT NULL COMMENT '厂商',
    `model` VARCHAR(100) DEFAULT NULL COMMENT '型号',
    `ip_address` VARCHAR(50) DEFAULT NULL COMMENT 'IP地址',
    `port` INT DEFAULT 37200 COMMENT '端口',
    `username` VARCHAR(50) DEFAULT NULL COMMENT '用户名',
    `password` VARCHAR(100) DEFAULT NULL COMMENT '密码',
    `status` TINYINT DEFAULT 0 COMMENT '状态:0-离线,1-在线',
    `last_heartbeat` TIMESTAMP NULL DEFAULT NULL COMMENT '最后心跳时间',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_device_id` (`device_id`),
    KEY `idx_ip_address` (`ip_address`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='GB28181设备表';

-- GB28181通道表
DROP TABLE IF EXISTS `gb28181_channel`;
CREATE TABLE `gb28181_channel` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '通道ID',
    `channel_id` VARCHAR(50) NOT NULL COMMENT '通道ID',
    `device_id` VARCHAR(50) NOT NULL COMMENT '设备ID',
    `channel_name` VARCHAR(100) DEFAULT NULL COMMENT '通道名称',
    `channel_type` TINYINT DEFAULT 0 COMMENT '通道类型:0-视频,1-音频,2-报警',
    `status` TINYINT DEFAULT 0 COMMENT '状态:0-离线,1-在线',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_channel_id` (`channel_id`),
    KEY `idx_device_id` (`device_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='GB28181通道表';

-- ============================================
-- 通话相关表
-- ============================================

-- 通话记录表
DROP TABLE IF EXISTS `call_record`;
CREATE TABLE `call_record` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '记录ID',
    `caller_number` VARCHAR(50) NOT NULL COMMENT '主叫号码',
    `callee_number` VARCHAR(50) NOT NULL COMMENT '被叫号码',
    `call_type` TINYINT NOT NULL COMMENT '通话类型:0-呼入,1-呼出,2-会议',
    `start_time` TIMESTAMP NOT NULL COMMENT '开始时间',
    `end_time` TIMESTAMP NULL DEFAULT NULL COMMENT '结束时间',
    `duration` INT DEFAULT 0 COMMENT '通话时长(秒)',
    `status` TINYINT NOT NULL COMMENT '状态:0-未接,1-已接,2-拒接,3-忙',
    `record_file` VARCHAR(255) DEFAULT NULL COMMENT '录音文件路径',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`id`),
    KEY `idx_caller_number` (`caller_number`),
    KEY `idx_callee_number` (`callee_number`),
    KEY `idx_start_time` (`start_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='通话记录表';

-- 会议表
DROP TABLE IF EXISTS `conference`;
CREATE TABLE `conference` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '会议ID',
    `conference_name` VARCHAR(100) NOT NULL COMMENT '会议名称',
    `conference_number` VARCHAR(50) NOT NULL COMMENT '会议号码',
    `create_user_id` BIGINT NOT NULL COMMENT '创建人ID',
    `start_time` TIMESTAMP NOT NULL COMMENT '开始时间',
    `end_time` TIMESTAMP NULL DEFAULT NULL COMMENT '结束时间',
    `status` TINYINT DEFAULT 0 COMMENT '状态:0-进行中,1-已结束',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_conference_number` (`conference_number`),
    KEY `idx_create_user_id` (`create_user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='会议表';

-- 会议成员表
DROP TABLE IF EXISTS `conference_member`;
CREATE TABLE `conference_member` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '成员ID',
    `conference_id` BIGINT NOT NULL COMMENT '会议ID',
    `member_number` VARCHAR(50) NOT NULL COMMENT '成员号码',
    `member_name` VARCHAR(100) DEFAULT NULL COMMENT '成员名称',
    `join_time` TIMESTAMP NOT NULL COMMENT '加入时间',
    `leave_time` TIMESTAMP NULL DEFAULT NULL COMMENT '离开时间',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`id`),
    KEY `idx_conference_id` (`conference_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='会议成员表';

-- ============================================
-- 录像相关表
-- ============================================

-- 录像计划表
DROP TABLE IF EXISTS `record_plan`;
CREATE TABLE `record_plan` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '计划ID',
    `plan_name` VARCHAR(100) NOT NULL COMMENT '计划名称',
    `channel_id` VARCHAR(50) NOT NULL COMMENT '通道ID',
    `record_type` TINYINT NOT NULL COMMENT '录像类型:0-定时,1-移动侦测,2-报警',
    `start_time` TIME NOT NULL COMMENT '开始时间',
    `end_time` TIME NOT NULL COMMENT '结束时间',
    `week_days` VARCHAR(20) DEFAULT NULL COMMENT '星期(1-7)',
    `status` TINYINT DEFAULT 1 COMMENT '状态:0-禁用,1-启用',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_channel_id` (`channel_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='录像计划表';

-- 录像文件表
DROP TABLE IF EXISTS `record_file`;
CREATE TABLE `record_file` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '文件ID',
    `channel_id` VARCHAR(50) NOT NULL COMMENT '通道ID',
    `file_name` VARCHAR(255) NOT NULL COMMENT '文件名',
    `file_path` VARCHAR(500) NOT NULL COMMENT '文件路径',
    `file_size` BIGINT DEFAULT 0 COMMENT '文件大小(字节)',
    `start_time` TIMESTAMP NOT NULL COMMENT '开始时间',
    `end_time` TIMESTAMP NOT NULL COMMENT '结束时间',
    `duration` INT DEFAULT 0 COMMENT '时长(秒)',
    `file_type` VARCHAR(20) DEFAULT 'mp4' COMMENT '文件类型',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`id`),
    KEY `idx_channel_id` (`channel_id`),
    KEY `idx_start_time` (`start_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='录像文件表';

-- ============================================
-- 报警相关表
-- ============================================

-- 报警记录表
DROP TABLE IF EXISTS `alarm_record`;
CREATE TABLE `alarm_record` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '报警ID',
    `device_id` VARCHAR(50) NOT NULL COMMENT '设备ID',
    `channel_id` VARCHAR(50) DEFAULT NULL COMMENT '通道ID',
    `alarm_type` TINYINT NOT NULL COMMENT '报警类型:0-移动侦测,1-遮挡,2-丢失,3-其他',
    `alarm_level` TINYINT NOT NULL COMMENT '报警级别:0-低,1-中,2-高',
    `alarm_time` TIMESTAMP NOT NULL COMMENT '报警时间',
    `alarm_content` TEXT DEFAULT NULL COMMENT '报警内容',
    `snapshot_url` VARCHAR(500) DEFAULT NULL COMMENT '抓图URL',
    `status` TINYINT DEFAULT 0 COMMENT '状态:0-未处理,1-已处理',
    `handle_user_id` BIGINT DEFAULT NULL COMMENT '处理人ID',
    `handle_time` TIMESTAMP NULL DEFAULT NULL COMMENT '处理时间',
    `handle_remark` TEXT DEFAULT NULL COMMENT '处理备注',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`id`),
    KEY `idx_device_id` (`device_id`),
    KEY `idx_alarm_time` (`alarm_time`),
    KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='报警记录表';

-- ============================================
-- 系统日志表
-- ============================================

-- 操作日志表
DROP TABLE IF EXISTS `sys_operation_log`;
CREATE TABLE `sys_operation_log` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '日志ID',
    `user_id` BIGINT DEFAULT NULL COMMENT '用户ID',
    `username` VARCHAR(50) DEFAULT NULL COMMENT '用户名',
    `operation` VARCHAR(100) NOT NULL COMMENT '操作',
    `method` VARCHAR(10) DEFAULT NULL COMMENT '请求方法',
    `url` VARCHAR(255) DEFAULT NULL COMMENT '请求URL',
    `ip_address` VARCHAR(50) DEFAULT NULL COMMENT 'IP地址',
    `status` TINYINT DEFAULT 1 COMMENT '状态:0-失败,1-成功',
    `error_message` TEXT DEFAULT NULL COMMENT '错误信息',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='操作日志表';
