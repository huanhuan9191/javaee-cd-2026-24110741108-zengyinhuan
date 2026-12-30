-- ============================================================
-- 可演示边界场景（第 2 轮评语整改：中期可演示性）
-- 用途：答辩/课堂演示时单独执行，构造三条具名、跨课程的边界用例并当场验证
--       五档等级与获得学分的触发器派生结果。
-- 前提：先执行 db/schema.sql + db/data.sql（或 db/database_init.sql）。
-- 说明：本脚本是「可选演示脚本」，不纳入默认初始化，避免改动主演示数据的
--       均分/及格率等统计口径（测试报告实测证据基于默认数据）。
--       执行后如需恢复默认数据，重新执行 db/database_init.sql 即可。
--       三个场景均为 UPDATE 覆盖已有行，成绩总条数仍为 100 条。
-- ============================================================
USE class_score_db;

-- ------------------------------------------------------------
-- 场景 A：学生 A（张伟，uid=5）高等数学 100 分 → 优秀，学分 4.0
--   对应 fn_score_grade 的 p_score >= 90 分支；满分上界
-- ------------------------------------------------------------
UPDATE score SET score = 100.00
WHERE student_id = 5 AND course_id = 1 AND exam_type = '期末';

-- ------------------------------------------------------------
-- 场景 B：学生 B（孙丽，uid=16）大学英语 0 分 → 不及格，学分 0.0
--   对应 p_score < 60 分支；零分下界。刻意与 A 不同课程，便于对比学分差异
-- ------------------------------------------------------------
UPDATE score SET score = 0.00
WHERE student_id = 16 AND course_id = 2 AND exam_type = '期末';

-- ------------------------------------------------------------
-- 场景 C：学生 C（马超，uid=17）数据结构 60 分 → 刚好及格，学分 4.0
--   对应 p_score >= 60 分支下界；与 59.99（不及格上界）形成临界对照
-- ------------------------------------------------------------
UPDATE score SET score = 60.00
WHERE student_id = 17 AND course_id = 3 AND exam_type = '期末';

-- ------------------------------------------------------------
-- 当场验证：BEFORE UPDATE 触发器应已自动刷新 grade_level / earned_credit
--   预期：100.00→优秀/4.0，0.00→不及格/0.0，60.00→及格/4.0
-- ------------------------------------------------------------
SELECT u.real_name AS 学生, c.course_name AS 课程, s.score AS 分数,
       s.grade_level AS 派生等级, s.earned_credit AS 派生学分,
       CASE
         WHEN s.score >= 90 THEN '优秀 [90,100]'
         WHEN s.score >= 80 THEN '良好 [80,90)'
         WHEN s.score >= 70 THEN '中等 [70,80)'
         WHEN s.score >= 60 THEN '及格 [60,70)'
         ELSE '不及格 [0,60)'
       END AS 应属分数段,
       CASE WHEN s.grade_level = fn_score_grade(s.score)
             AND s.earned_credit = fn_score_credit(s.score, s.course_id)
            THEN '一致' ELSE '不一致' END AS 触发器复核
FROM score s
JOIN user u ON s.student_id = u.uid
JOIN course c ON s.course_id = c.cid
WHERE (s.student_id = 5  AND s.course_id = 1)
   OR (s.student_id = 16 AND s.course_id = 2)
   OR (s.student_id = 17 AND s.course_id = 3)
ORDER BY s.student_id;

-- 与课程学分联动复核：及格获得全额学分，不及格为 0
SELECT 'A 满分' AS 场景, 100.00 AS 分数, fn_score_grade(100.00) AS 等级,
       fn_score_credit(100.00, 1) AS 获得学分
UNION ALL SELECT 'B 零分', 0.00, fn_score_grade(0.00), fn_score_credit(0.00, 2)
UNION ALL SELECT 'C 刚好及格', 60.00, fn_score_grade(60.00), fn_score_credit(60.00, 3)
UNION ALL SELECT 'C-1 临界下探', 59.99, fn_score_grade(59.99), fn_score_credit(59.99, 3);

-- 规模自检：执行本脚本不应改变成绩总条数
SELECT COUNT(*) AS 成绩总条数 FROM score;
