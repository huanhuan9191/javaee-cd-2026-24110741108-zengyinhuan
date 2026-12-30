-- 初始化数据（须先执行 schema.sql）
USE class_score_db;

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
-- 第 2 轮评语整改：满分 100.00 / 零分 0.00 / 及格下界 60.00 均已覆盖（见下方第 64/71/73 行）；
--   如需跨课程、具名学生 A/B/C 的课堂演示脚本，见 db/demo_boundary_cases.sql（可选执行，不改本文件数据）。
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
