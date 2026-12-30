-- ============================================================
-- 一键初始化脚本 = db/schema.sql + db/data.sql
-- 包含：4 张表、2 个函数、3 个触发器、2 个存储过程、100 条成绩（含边界值与空值）
-- ============================================================

-- ============================================================
-- 班级学生成绩管理系统  数据库结构脚本（DDL + 函数 + 触发器 + 存储过程）
-- 数据库：class_score_db    字符集：utf8mb4    MySQL 8.0
-- 说明：先执行本文件建库建表，再执行 db/data.sql 写入演示与边界数据
-- 提示：若本机开启二进制日志，请先执行 SET GLOBAL log_bin_trust_function_creators = 1;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='班级';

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
    create_time DATETIME     DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_user_role CHECK (role IN (0, 1, 2))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户';

-- ------------------------------------------------------------
-- 3. 课程表
-- ------------------------------------------------------------
CREATE TABLE course (
    cid         INT AUTO_INCREMENT PRIMARY KEY,
    course_name VARCHAR(50)   NOT NULL COMMENT '课程名称',
    credit      DECIMAL(3,1)  DEFAULT 3.0 COMMENT '学分',
    teacher_id  INT           DEFAULT 0 COMMENT '授课教师uid',
    create_time DATETIME      DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_course_credit CHECK (credit >= 0 AND credit <= 20)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='课程';

-- ------------------------------------------------------------
-- 4. 成绩表（核心表）
--    score 允许 NULL：用于演示「空值容错」，业务层 ScoreSaveServlet 会跳过空输入
--    grade_level / earned_credit 为派生字段，由触发器自动维护，禁止手工填写
-- ------------------------------------------------------------
CREATE TABLE score (
    sid           INT AUTO_INCREMENT PRIMARY KEY,
    student_id    INT           NOT NULL COMMENT '学生uid',
    course_id     INT           NOT NULL COMMENT '课程cid',
    score         DECIMAL(5,2)  DEFAULT NULL COMMENT '分数(0~100，NULL表示未录入/空值)',
    exam_type     VARCHAR(20)   DEFAULT '期末' COMMENT '考试类型',
    grade_level   VARCHAR(10)   DEFAULT '' COMMENT '等级：优秀/良好/中等/及格/不及格（触发器派生）',
    earned_credit DECIMAL(4,1)  DEFAULT 0.0 COMMENT '获得学分：及格为课程学分，不及格为0（触发器派生）',
    create_time   DATETIME      DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_stu_course (student_id, course_id, exam_type),
    KEY idx_course (course_id),
    CONSTRAINT chk_score_range CHECK (score IS NULL OR (score >= 0 AND score <= 100))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='成绩';

-- ============================================================
-- 5. 业务规则函数（与需求规格说明书 3.5 节五档分段标准一致）
-- ============================================================
DELIMITER $$

DROP FUNCTION IF EXISTS fn_score_grade$$
CREATE FUNCTION fn_score_grade(p_score DECIMAL(5,2))
RETURNS VARCHAR(10)
DETERMINISTIC
BEGIN
    -- 空值按 0 分容错，与 Java 侧 rs.getDouble("score") 返回 0.0 的行为一致
    IF p_score IS NULL THEN
        RETURN '不及格';
    END IF;
    IF p_score >= 90 THEN
        RETURN '优秀';
    ELSEIF p_score >= 80 THEN
        RETURN '良好';
    ELSEIF p_score >= 70 THEN
        RETURN '中等';
    ELSEIF p_score >= 60 THEN
        RETURN '及格';
    ELSE
        RETURN '不及格';
    END IF;
END$$

DROP FUNCTION IF EXISTS fn_score_credit$$
CREATE FUNCTION fn_score_credit(p_score DECIMAL(5,2), p_course_id INT)
RETURNS DECIMAL(4,1)
READS SQL DATA
BEGIN
    DECLARE v_credit DECIMAL(3,1) DEFAULT 0.0;
    IF p_score IS NULL OR p_score < 60 THEN
        RETURN 0.0;
    END IF;
    SELECT credit INTO v_credit FROM course WHERE cid = p_course_id;
    RETURN IFNULL(v_credit, 0.0);
END$$

-- ============================================================
-- 6. score 表触发器：自动计算等级与获得学分
-- ============================================================

DROP TRIGGER IF EXISTS trg_score_before_insert$$
CREATE TRIGGER trg_score_before_insert
BEFORE INSERT ON score FOR EACH ROW
BEGIN
    SET NEW.grade_level = fn_score_grade(NEW.score);
    SET NEW.earned_credit = fn_score_credit(NEW.score, NEW.course_id);
END$$

DROP TRIGGER IF EXISTS trg_score_before_update$$
CREATE TRIGGER trg_score_before_update
BEFORE UPDATE ON score FOR EACH ROW
BEGIN
    SET NEW.grade_level = fn_score_grade(NEW.score);
    SET NEW.earned_credit = fn_score_credit(NEW.score, NEW.course_id);
END$$

-- 课程学分变更后，同步刷新该课程已录入成绩的获得学分
DROP TRIGGER IF EXISTS trg_course_after_update$$
CREATE TRIGGER trg_course_after_update
AFTER UPDATE ON course FOR EACH ROW
BEGIN
    IF NEW.credit <> OLD.credit THEN
        UPDATE score
        SET earned_credit = CASE WHEN score IS NULL OR score < 60 THEN 0.0 ELSE NEW.credit END
        WHERE course_id = NEW.cid;
    END IF;
END$$

-- ============================================================
-- 7. 存储过程：统计口径复核与派生字段回填
-- ============================================================

-- 与 ScoreDAO.statByClassCourse() 口径一致，供答辩/测试交叉核对
DROP PROCEDURE IF EXISTS sp_class_course_stat$$
CREATE PROCEDURE sp_class_course_stat(
    IN p_class_id INT,
    IN p_course_id INT,
    IN p_exam_type VARCHAR(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci
)
BEGIN
    SELECT
        COUNT(*)                                                              AS total,
        ROUND(IFNULL(AVG(score), 0), 2)                                       AS avg_score,
        IFNULL(MAX(score), 0)                                                 AS max_score,
        IFNULL(MIN(score), 0)                                                 AS min_score,
        ROUND(IFNULL(SUM(CASE WHEN score >= 60 THEN 1 ELSE 0 END) * 100.0
              / NULLIF(COUNT(*), 0), 0), 2)                                   AS pass_rate,
        ROUND(IFNULL(SUM(CASE WHEN score >= 90 THEN 1 ELSE 0 END) * 100.0
              / NULLIF(COUNT(*), 0), 0), 2)                                   AS excellent_rate,
        SUM(CASE WHEN score >= 90 THEN 1 ELSE 0 END)                          AS cnt_excellent,
        SUM(CASE WHEN score >= 80 AND score < 90 THEN 1 ELSE 0 END)           AS cnt_good,
        SUM(CASE WHEN score >= 70 AND score < 80 THEN 1 ELSE 0 END)           AS cnt_medium,
        SUM(CASE WHEN score >= 60 AND score < 70 THEN 1 ELSE 0 END)           AS cnt_pass,
        SUM(CASE WHEN score IS NULL OR score < 60 THEN 1 ELSE 0 END)          AS cnt_fail
    FROM score s
    JOIN user u ON s.student_id = u.uid
    WHERE u.class_id = p_class_id
      AND s.course_id = p_course_id
      AND s.exam_type = p_exam_type;
END$$

-- 历史数据或批量导入后全量回填等级与学分
DROP PROCEDURE IF EXISTS sp_recalc_all_score_derived$$
CREATE PROCEDURE sp_recalc_all_score_derived()
BEGIN
    UPDATE score
    SET grade_level = fn_score_grade(score),
        earned_credit = fn_score_credit(score, course_id);
END$$

DELIMITER ;

-- 初始化数据（须先执行 schema.sql）

-- ============================================================
-- 初始化数据
-- 密码统一为 123456（MD5：e10adc3949ba59abbe56e057f20f883e）
-- 规模：2 班级、3 教师、20 学生、5 课程、100 条成绩（含 10 条边界值 + 1 条空值）
-- ============================================================

-- 班级
INSERT INTO class (cls_name, grade, teacher_id) VALUES
('计算机2301班', '2023级', 2),
('软件工程2302班', '2023级', 3);

-- 管理员 + 教师
INSERT INTO user (username, password, real_name, role, student_no, class_id, phone) VALUES
('admin',    'e10adc3949ba59abbe56e057f20f883e', '系统管理员', 0, '', 0, '13800000000'),
('teacher1', 'e10adc3949ba59abbe56e057f20f883e', '张明远',     1, '', 0, '13800000001'),
('teacher2', 'e10adc3949ba59abbe56e057f20f883e', '李文静',     1, '', 0, '13800000002'),
('teacher3', 'e10adc3949ba59abbe56e057f20f883e', '王志强',     1, '', 0, '13800000003');

-- 20 名学生（1 班 10 人，2 班 10 人）
INSERT INTO user (username, password, real_name, role, student_no, class_id, phone) VALUES
('stu230101', 'e10adc3949ba59abbe56e057f20f883e', '张伟',   2, '2023010101', 1, '13900000101'),
('stu230102', 'e10adc3949ba59abbe56e057f20f883e', '王芳',   2, '2023010102', 1, '13900000102'),
('stu230103', 'e10adc3949ba59abbe56e057f20f883e', '李娜',   2, '2023010103', 1, '13900000103'),
('stu230104', 'e10adc3949ba59abbe56e057f20f883e', '刘洋',   2, '2023010104', 1, '13900000104'),
('stu230105', 'e10adc3949ba59abbe56e057f20f883e', '陈静',   2, '2023010105', 1, '13900000105'),
('stu230106', 'e10adc3949ba59abbe56e057f20f883e', '杨帆',   2, '2023010106', 1, '13900000106'),
('stu230107', 'e10adc3949ba59abbe56e057f20f883e', '赵磊',   2, '2023010107', 1, '13900000107'),
('stu230108', 'e10adc3949ba59abbe56e057f20f883e', '黄敏',   2, '2023010108', 1, '13900000108'),
('stu230109', 'e10adc3949ba59abbe56e057f20f883e', '周杰',   2, '2023010109', 1, '13900000109'),
('stu230110', 'e10adc3949ba59abbe56e057f20f883e', '吴倩',   2, '2023010110', 1, '13900000110'),
('stu230201', 'e10adc3949ba59abbe56e057f20f883e', '徐明',   2, '2023020201', 2, '13900000201'),
('stu230202', 'e10adc3949ba59abbe56e057f20f883e', '孙丽',   2, '2023020202', 2, '13900000202'),
('stu230203', 'e10adc3949ba59abbe56e057f20f883e', '马超',   2, '2023020203', 2, '13900000203'),
('stu230204', 'e10adc3949ba59abbe56e057f20f883e', '朱婷',   2, '2023020204', 2, '13900000204'),
('stu230205', 'e10adc3949ba59abbe56e057f20f883e', '胡军',   2, '2023020205', 2, '13900000205'),
('stu230206', 'e10adc3949ba59abbe56e057f20f883e', '郭雪',   2, '2023020206', 2, '13900000206'),
('stu230207', 'e10adc3949ba59abbe56e057f20f883e', '何伟',   2, '2023020207', 2, '13900000207'),
('stu230208', 'e10adc3949ba59abbe56e057f20f883e', '高翔',   2, '2023020208', 2, '13900000208'),
('stu230209', 'e10adc3949ba59abbe56e057f20f883e', '林小雨', 2, '2023020209', 2, '13900000209'),
('stu230210', 'e10adc3949ba59abbe56e057f20f883e', '罗佳',   2, '2023020210', 2, '13900000210');

-- 课程
INSERT INTO course (course_name, credit, teacher_id) VALUES
('高等数学',      4.0, 2),
('大学英语',      3.0, 3),
('数据结构',      4.0, 2),
('Java程序设计',  3.5, 2),
('计算机网络',    3.0, 3);

-- 成绩基础数据：每位学生 × 每门课程 一条记录（共 100 条），公式生成 52~99 分
-- 注意：BEFORE INSERT 触发器会同步计算 grade_level 与 earned_credit
INSERT INTO score (student_id, course_id, score, exam_type)
SELECT u.uid, c.cid, 52 + MOD(u.uid * 7 + c.cid * 13, 48), '期末'
FROM user u JOIN course c
WHERE u.role = 2;

-- ------------------------------------------------------------
-- 边界值测试用例（覆盖五档分段临界点、满分、零分、空值）
-- 第 2 轮评语整改：满分 100.00 / 零分 0.00 / 及格下界 60.00 均已覆盖；
--   具名学生 A/B/C 的跨课程课堂演示脚本见 db/demo_boundary_cases.sql（可选执行）
-- BEFORE UPDATE 触发器自动刷新等级与学分，无需手工赋值
-- ------------------------------------------------------------
UPDATE score SET score = 100.00 WHERE student_id = 5  AND course_id = 1 AND exam_type = '期末'; -- 满分，优秀
UPDATE score SET score =  90.00 WHERE student_id = 6  AND course_id = 1 AND exam_type = '期末'; -- 优秀下界
UPDATE score SET score =  89.99 WHERE student_id = 7  AND course_id = 1 AND exam_type = '期末'; -- 良好上界
UPDATE score SET score =  80.00 WHERE student_id = 8  AND course_id = 1 AND exam_type = '期末'; -- 良好下界
UPDATE score SET score =  79.99 WHERE student_id = 9  AND course_id = 1 AND exam_type = '期末'; -- 中等上界
UPDATE score SET score =  70.00 WHERE student_id = 10 AND course_id = 1 AND exam_type = '期末'; -- 中等下界
UPDATE score SET score =  69.99 WHERE student_id = 11 AND course_id = 1 AND exam_type = '期末'; -- 及格上界
UPDATE score SET score =  60.00 WHERE student_id = 12 AND course_id = 1 AND exam_type = '期末'; -- 及格下界
UPDATE score SET score =  59.99 WHERE student_id = 13 AND course_id = 1 AND exam_type = '期末'; -- 不及格上界
UPDATE score SET score =   0.00 WHERE student_id = 14 AND course_id = 1 AND exam_type = '期末'; -- 零分
UPDATE score SET score =   NULL WHERE student_id = 15 AND course_id = 2 AND exam_type = '期末'; -- 空值容错

-- ------------------------------------------------------------
-- 快速自检
-- ------------------------------------------------------------
SELECT '班级数' AS 项目, COUNT(*) AS 数量 FROM class
UNION ALL SELECT '教师数', COUNT(*) FROM user WHERE role = 1
UNION ALL SELECT '学生数', COUNT(*) FROM user WHERE role = 2
UNION ALL SELECT '课程数', COUNT(*) FROM course
UNION ALL SELECT '成绩记录', COUNT(*) FROM score
UNION ALL SELECT '派生等级非空数', COUNT(*) FROM score WHERE grade_level <> ''
UNION ALL SELECT '空值成绩数', COUNT(*) FROM score WHERE score IS NULL;

-- 边界值 + 派生字段核对（满分/零分/五档临界/NULL）
SELECT s.sid, u.real_name AS 姓名, c.course_name AS 课程, s.score AS 分数,
       s.grade_level AS 派生等级, s.earned_credit AS 派生学分
FROM score s
JOIN user u ON s.student_id = u.uid
JOIN course c ON s.course_id = c.cid
WHERE (s.course_id = 1 AND s.student_id BETWEEN 5 AND 14)
   OR (s.course_id = 2 AND s.student_id = 15)
ORDER BY s.course_id, s.student_id;

-- 存储过程复核：计算机2301班 + 高等数学 + 期末（五档人数之和应等于 total）
CALL sp_class_course_stat(1, 1, '期末');
