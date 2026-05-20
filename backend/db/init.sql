-- qualification-agent - 数据库初始化脚本
-- MySQL 8.0+
-- 运行方式: mysql -u root -p < init.sql

CREATE DATABASE IF NOT EXISTS qualification_agent
    DEFAULT CHARACTER SET utf8mb4
    DEFAULT COLLATE utf8mb4_unicode_ci;

USE qualification_agent;

-- ============================================================
-- 1. 企业表
-- ============================================================
CREATE TABLE IF NOT EXISTS `enterprise` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    `enterprise_name` VARCHAR(200) NOT NULL COMMENT '企业全称',
    `unified_credit_code` VARCHAR(18) NULL UNIQUE COMMENT '统一社会信用代码',
    `legal_person_name` VARCHAR(50) NOT NULL COMMENT '法人姓名',
    `legal_person_phone` VARCHAR(20) NOT NULL COMMENT '法人手机号',
    `legal_person_email` VARCHAR(100) NULL COMMENT '法人邮箱',
    `business_address` VARCHAR(500) NULL COMMENT '企业地址',
    `business_license_img` VARCHAR(500) NULL COMMENT '营业执照图片URL',
    `industry_category` VARCHAR(50) NULL COMMENT '所属行业分类',
    `employee_count` INT NULL COMMENT '员工人数',
    `plan_id` INT NOT NULL DEFAULT 1 COMMENT '当前套餐ID',
    `plan_expire_at` DATETIME NULL COMMENT '套餐到期时间',
    `status` TINYINT NOT NULL DEFAULT 1 COMMENT '状态：0禁用/1正常/2待审核',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NULL ON UPDATE CURRENT_TIMESTAMP,
    `deleted_at` DATETIME NULL COMMENT '软删除时间',
    INDEX `idx_credit_code` (`unified_credit_code`),
    INDEX `idx_phone` (`legal_person_phone`),
    INDEX `idx_plan` (`plan_id`),
    INDEX `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='企业账号表';

-- ============================================================
-- 2. 企业档案表
-- ============================================================
CREATE TABLE IF NOT EXISTS `enterprise_profile` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `enterprise_id` BIGINT UNSIGNED NOT NULL UNIQUE COMMENT '关联企业ID',
    `basic_info` JSON NULL COMMENT '基本信息JSON',
    `financial_data` JSON NULL COMMENT '财务数据JSON',
    `tech_personnel` JSON NULL COMMENT '技术人员列表JSON',
    `project_records` JSON NULL COMMENT '项目业绩列表JSON',
    `certificates` JSON NULL COMMENT '已有证书资质JSON',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NULL ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`enterprise_id`) REFERENCES `enterprise`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='企业详细档案表';

-- ============================================================
-- 3. 资质类型表
-- ============================================================
CREATE TABLE IF NOT EXISTS `qualification_type` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `code` VARCHAR(50) NOT NULL UNIQUE COMMENT '资质代码',
    `name` VARCHAR(200) NOT NULL COMMENT '资质名称',
    `issuing_authority` VARCHAR(200) NULL COMMENT '发证机构',
    `industry_tags` JSON NULL COMMENT '行业标签',
    `required_fields` JSON NULL COMMENT '申报必填字段列表',
    `description` TEXT NULL COMMENT '资质说明',
    `status` TINYINT NOT NULL DEFAULT 1 COMMENT '状态：0草稿/1生效/2历史',
    `sort_order` INT NOT NULL DEFAULT 0 COMMENT '排序',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NULL ON UPDATE CURRENT_TIMESTAMP,
    INDEX `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='资质类型字典表';

-- ============================================================
-- 4. 资质标准版本表
-- ============================================================
CREATE TABLE IF NOT EXISTS `qualification_standard_version` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `qualification_type_id` BIGINT UNSIGNED NOT NULL COMMENT '关联资质类型',
    `version_code` VARCHAR(20) NOT NULL COMMENT '版本号如v2025.1',
    `version_name` VARCHAR(100) NULL COMMENT '版本名称',
    `effective_date` DATE NULL COMMENT '生效日期',
    `expiration_date` DATE NULL COMMENT '失效日期',
    `source_document` VARCHAR(500) NULL COMMENT '原始政策文件URL',
    `change_summary` TEXT NULL COMMENT '变更说明',
    `status` TINYINT NOT NULL DEFAULT 0 COMMENT '状态：0草稿/1生效/2历史',
    `created_by` BIGINT UNSIGNED NULL COMMENT '创建人',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NULL ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`qualification_type_id`) REFERENCES `qualification_type`(`id`) ON DELETE CASCADE,
    UNIQUE KEY `uk_type_version` (`qualification_type_id`, `version_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='资质标准版本表';

-- ============================================================
-- 5. 资质条款表
-- ============================================================
CREATE TABLE IF NOT EXISTS `qualification_clause` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `standard_version_id` BIGINT UNSIGNED NOT NULL COMMENT '关联标准版本',
    `clause_no` VARCHAR(20) NULL COMMENT '条款编号如3.2.1',
    `category` VARCHAR(50) NULL COMMENT '分类：注册资本/人员要求等',
    `title` VARCHAR(200) NULL COMMENT '条款标题',
    `requirement_type` VARCHAR(20) NULL COMMENT 'threshold/enumeration/narrative',
    `requirement_content` TEXT NULL COMMENT '条款原文',
    `requirement_rule` JSON NULL COMMENT '结构化规则JSON',
    `weight` INT NOT NULL DEFAULT 5 COMMENT 'AI权重1-10',
    `is_required` TINYINT NOT NULL DEFAULT 1 COMMENT '0可选/1必填',
    `example_text` TEXT NULL COMMENT '合格案例示例',
    `sort_order` INT NOT NULL DEFAULT 0 COMMENT '排序',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NULL ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`standard_version_id`) REFERENCES `qualification_standard_version`(`id`) ON DELETE CASCADE,
    INDEX `idx_version` (`standard_version_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='资质条款表';

-- ============================================================
-- 6. 资质申报记录表
-- ============================================================
CREATE TABLE IF NOT EXISTS `qualification_application` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `application_no` VARCHAR(50) NOT NULL UNIQUE COMMENT '申报编号',
    `enterprise_id` BIGINT UNSIGNED NOT NULL COMMENT '关联企业',
    `qualification_type_id` BIGINT UNSIGNED NOT NULL COMMENT '资质类型',
    `status` TINYINT NOT NULL DEFAULT 1 COMMENT '状态：1生成中/2已完成/3已下载/4已提交审核',
    `input_data` JSON NULL COMMENT '本次申报输入数据',
    `output_data` JSON NULL COMMENT 'AI生成内容',
    `generated_files` JSON NULL COMMENT '生成的文件列表',
    `ai_tokens_used` INT NULL COMMENT '本次消耗tokens',
    `ai_cost` DECIMAL(10,4) NULL COMMENT '本次AI成本(元)',
    `processing_time_ms` INT NULL COMMENT '处理耗时ms',
    `completed_at` DATETIME NULL COMMENT '完成时间',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NULL ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`enterprise_id`) REFERENCES `enterprise`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`qualification_type_id`) REFERENCES `qualification_type`(`id`),
    INDEX `idx_enterprise` (`enterprise_id`),
    INDEX `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='资质申报记录表';

-- ============================================================
-- 7. 资质模板表
-- ============================================================
CREATE TABLE IF NOT EXISTS `qualification_template` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `qualification_type_id` BIGINT UNSIGNED NOT NULL COMMENT '资质类型',
    `template_name` VARCHAR(200) NOT NULL COMMENT '模板名称',
    `template_file_url` VARCHAR(500) NULL COMMENT '模板文件URL',
    `file_type` VARCHAR(20) NULL COMMENT 'docx/pdf',
    `template_vars` JSON NULL COMMENT '模板变量定义',
    `ai_prompt` TEXT NULL COMMENT 'AI生成Prompt',
    `version` VARCHAR(20) NOT NULL DEFAULT 'v1.0' COMMENT '模板版本',
    `status` TINYINT NOT NULL DEFAULT 1 COMMENT '0禁用/1启用',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NULL ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`qualification_type_id`) REFERENCES `qualification_type`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='资质申报模板表';

-- ============================================================
-- 8. 套餐表
-- ============================================================
CREATE TABLE IF NOT EXISTS `plan` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `code` VARCHAR(30) NOT NULL UNIQUE COMMENT 'free/basic/premium',
    `name` VARCHAR(50) NOT NULL COMMENT '套餐名称',
    `price_monthly` DECIMAL(10,2) NULL COMMENT '月费(元)',
    `price_yearly` DECIMAL(10,2) NULL COMMENT '年费(元)',
    `monthly_limit` INT NOT NULL COMMENT '每月文件生成次数，-1=不限',
    `rate_limit_per_min` INT NOT NULL COMMENT '每分钟API限制，0=不限',
    `qualification_types_count` INT NULL COMMENT '支持资质类型数，0=不限',
    `history_months` INT NULL COMMENT '历史记录保留月数',
    `features` JSON NULL COMMENT '额外功能列表',
    `status` TINYINT NOT NULL DEFAULT 1 COMMENT '0隐藏/1显示',
    `sort_order` INT NOT NULL DEFAULT 0,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='套餐字典表';

-- ============================================================
-- 9. 企业订阅表
-- ============================================================
CREATE TABLE IF NOT EXISTS `subscription` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `subscription_no` VARCHAR(50) NOT NULL UNIQUE COMMENT '订阅编号',
    `enterprise_id` BIGINT UNSIGNED NOT NULL COMMENT '关联企业',
    `plan_id` BIGINT UNSIGNED NOT NULL COMMENT '套餐ID',
    `billing_cycle` VARCHAR(10) NULL COMMENT 'monthly/yearly',
    `amount` DECIMAL(10,2) NOT NULL COMMENT '实付金额',
    `payment_method` VARCHAR(20) NULL COMMENT 'wechat/alipay/transfer',
    `payment_status` TINYINT NOT NULL DEFAULT 0 COMMENT '0待支付/1已支付/2已退款',
    `paid_at` DATETIME NULL COMMENT '支付时间',
    `expire_at` DATETIME NULL COMMENT '到期时间',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (`enterprise_id`) REFERENCES `enterprise`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`plan_id`) REFERENCES `plan`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='企业订阅记录表';

-- ============================================================
-- 10. AI调用日志表
-- ============================================================
CREATE TABLE IF NOT EXISTS `ai_usage_log` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `application_id` BIGINT UNSIGNED NULL COMMENT '关联申报记录',
    `enterprise_id` BIGINT UNSIGNED NOT NULL COMMENT '关联企业',
    `api_type` VARCHAR(20) NULL COMMENT 'deepseek/other',
    `model_name` VARCHAR(50) NULL COMMENT '模型名称',
    `input_tokens` INT NULL COMMENT '输入tokens',
    `output_tokens` INT NULL COMMENT '输出tokens',
    `total_tokens` INT NULL COMMENT '总tokens',
    `cost` DECIMAL(10,6) NULL COMMENT '成本(元)',
    `latency_ms` INT NULL COMMENT '耗时ms',
    `status` TINYINT NOT NULL DEFAULT 1 COMMENT '0失败/1成功',
    `error_msg` TEXT NULL COMMENT '错误信息',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_enterprise` (`enterprise_id`),
    INDEX `idx_created` (`created_at`),
    INDEX `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='AI调用日志表';

-- ============================================================
-- 11. 标准变更记录表
-- ============================================================
CREATE TABLE IF NOT EXISTS `standard_change_log` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `standard_version_id` BIGINT UNSIGNED NOT NULL COMMENT '被修改版本',
    `clause_id` BIGINT UNSIGNED NULL COMMENT '被修改条款',
    `change_type` VARCHAR(20) NULL COMMENT 'add/modify/delete',
    `before_content` TEXT NULL COMMENT '变更前',
    `after_content` TEXT NULL COMMENT '变更后',
    `change_reason` VARCHAR(500) NULL COMMENT '变更原因',
    `changed_by` BIGINT UNSIGNED NULL COMMENT '变更人',
    `changed_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (`standard_version_id`) REFERENCES `qualification_standard_version`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`clause_id`) REFERENCES `qualification_clause`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='标准变更记录表';

-- ============================================================
-- 12. 训练案例表
-- ============================================================
CREATE TABLE IF NOT EXISTS `training_sample` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `qualification_type_id` BIGINT UNSIGNED NOT NULL COMMENT '关联资质',
    `sample_name` VARCHAR(200) NULL COMMENT '案例名称（脱敏）',
    `enterprise_profile` JSON NULL COMMENT '企业档案（脱敏）',
    `application_content` JSON NULL COMMENT '申报材料内容',
    `application_files` JSON NULL COMMENT '申报文件列表',
    `quality_grade` VARCHAR(5) NULL COMMENT 'A/B/C',
    `format_score` INT NULL COMMENT '格式评分0-100',
    `completeness_score` INT NULL COMMENT '完整度评分',
    `expression_score` INT NULL COMMENT '语言评分',
    `notes` TEXT NULL COMMENT '标注要点',
    `annotated_by` BIGINT UNSIGNED NULL COMMENT '标注人',
    `annotated_at` DATETIME NULL COMMENT '标注时间',
    `usage_count` INT NOT NULL DEFAULT 0 COMMENT '被引用次数',
    `status` TINYINT NOT NULL DEFAULT 1 COMMENT '0待审核/1可用/2已废弃',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (`qualification_type_id`) REFERENCES `qualification_type`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='训练案例表';

-- ============================================================
-- 13. Prompt模板表
-- ============================================================
CREATE TABLE IF NOT EXISTS `prompt_template` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `qualification_type_id` BIGINT UNSIGNED NOT NULL COMMENT '关联资质',
    `version_id` BIGINT UNSIGNED NULL COMMENT '关联标准版本',
    `system_prompt` TEXT NULL COMMENT '系统指令',
    `user_template` TEXT NULL COMMENT '用户Prompt模板',
    `temperature` DECIMAL(3,2) NOT NULL DEFAULT 0.30 COMMENT '温度参数',
    `max_tokens` INT NOT NULL DEFAULT 4000 COMMENT '最大token',
    `fewshot_samples` JSON NULL COMMENT 'Few-shot案例ID列表',
    `status` TINYINT NOT NULL DEFAULT 0 COMMENT '0草稿/1启用/2归档',
    `test_results` JSON NULL COMMENT '测试结果',
    `ab_test_id` BIGINT UNSIGNED NULL COMMENT 'A/B测试组',
    `created_by` BIGINT UNSIGNED NULL COMMENT '创建人',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NULL ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`qualification_type_id`) REFERENCES `qualification_type`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Prompt模板表';

-- ============================================================
-- 初始化套餐数据
-- ============================================================
INSERT INTO `plan` (`code`, `name`, `price_monthly`, `price_yearly`, `monthly_limit`, `rate_limit_per_min`, `qualification_types_count`, `history_months`, `features`, `sort_order`) VALUES
('free', '免费版', 0.00, 0.00, 10, 2, 2, 0, '[]', 1),
('basic', '基础版', 299.00, 2999.00, 100, 10, 0, 3, '["支持全部资质类型","3个月历史记录"]', 2),
('premium', '高级版', 799.00, 7999.00, -1, 0, 0, 12, '["不限次数","12个月历史记录","批量导出","专属客服","优先处理"]', 3);

-- ============================================================
-- 初始化资质类型数据（第一版覆盖）
-- ============================================================
INSERT INTO `qualification_type` (`code`, `name`, `issuing_authority`, `industry_tags`, `description`, `status`, `sort_order`) VALUES
('CCRC-ITSS3', '信息系统集成及服务资质（三级）', '中国电子信息行业联合会', '["信息系统集成","网络安全"]', '适用于从事信息系统集成业务的企业，证明其具备相应的技术实力和管理能力。', 1, 1),
('CISP-2024', '网络安全服务资质（CISP）', '中国信息安全测评中心', '["网络安全","信息安全"]', '适用于从事网络安全服务的企业，证明其具备专业安全服务能力。', 1, 2),
('HIGH-TECH', '高新技术企业认定', '科技部/税务局', '["高新技术","研发"]', '适用于拥有核心技术知识产权的企业，享受税收优惠政策。', 1, 3),
('CSIP-4', '软件企业认定（CSIP）', '工信部', '["软件","信息技术"]', '适用于软件企业，证明其软件开发和集成服务能力。', 1, 4),
('ISO27001', 'ISO 27001信息安全管理体系认证', '第三方认证机构', '["信息安全","管理"]', '适用于建立信息安全管理体系的企业，证明其信息安全管理能力。', 1, 5);

SELECT '✅ 数据库初始化完成！共创建 13 张表' AS result;
