-- ============================================================
-- 班级学生成绩管理系统  数据库初始化脚本
-- 数据库：class_score_db    字符集：utf8mb4
-- 说明：直接 source 本文件即可建库、建表并写入演示数据
-- ============================================================

DROP DATABASE IF EXISTS class_score_db;
CREATE DATABASE class_score_db DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE class_score_db;

-- ------------------------------------------------------------
-- 1. 班级表
-- ------------------------------------------------------------
CREATE TABLE class (
    cls_id      INT AUTO_INCREMENT PRIMARY KEY,
    cls_name    VARCHAR(50)  NOT NULL COMMENT '班级名称',
    grade       VARCHAR(20)  NOT NULL COMMENT '年级',
    teacher_id  INT          DEFAULT 0 COMMENT '班主任(教师uid)',
    create_time DATETIME     DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='班级';

-- ------------------------------------------------------------
-- 2. 用户表（管理员 / 教师 / 学生）
-- ------------------------------------------------------------
CREATE TABLE user (
    uid         INT AUTO_INCREMENT PRIMARY KEY,
    username    VARCHAR(50)  NOT NULL UNIQUE COMMENT '登录账号',
    password    VARCHAR(64)  NOT NULL COMMENT 'MD5 密码',
    real_name   VARCHAR(50)  NOT NULL COMMENT '真实姓名',
    role        INT          NOT NULL DEFAULT 2 COMMENT '0管理员 1教师 2学生',
    student_no  VARCHAR(20)  DEFAULT '' COMMENT '学号(学生)',
    class_id    INT          DEFAULT 0 COMMENT '所属班级(学生)',
    phone       VARCHAR(20)  DEFAULT '',
    create_time DATETIME     DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户';

-- ------------------------------------------------------------
-- 3. 课程表
-- ------------------------------------------------------------
CREATE TABLE course (
    cid         INT AUTO_INCREMENT PRIMARY KEY,
    course_name VARCHAR(50)   NOT NULL COMMENT '课程名称',
    credit      DECIMAL(3,1)  DEFAULT 3.0 COMMENT '学分',
    teacher_id  INT           DEFAULT 0 COMMENT '授课教师uid',
    create_time DATETIME      DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='课程';

-- ------------------------------------------------------------
-- 4. 成绩表（核心表）
-- ------------------------------------------------------------
CREATE TABLE score (
    sid         INT AUTO_INCREMENT PRIMARY KEY,
    student_id  INT           NOT NULL COMMENT '学生uid',
    course_id   INT           NOT NULL COMMENT '课程cid',
    score       DECIMAL(5,2)  NOT NULL COMMENT '分数',
    exam_type   VARCHAR(20)   DEFAULT '期末' COMMENT '考试类型',
    create_time DATETIME      DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_stu_course (student_id, course_id, exam_type),
    KEY idx_course (course_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='成绩';
