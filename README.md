# 班级学生成绩管理系统

> **课程**：《Java EE及高级开发课程设计》
> **题目名称**：班级学生成绩管理系统
> **抽题编号**：`J-4A`　**题目类别**：班级学生成绩管理系统　**难度级别**：综合
> **学号 / 姓名**：24110741108-曾银环（24软工2班）
> **课程仓库**：`javaee-cd-2026-24110741108-zengyinhuan`（https://github.com/huanhuan9191/javaee-cd-2026-24110741108-zengyinhuan）
> **技术栈**：Servlet 4.0 + JSP + JSTL + JDBC + MySQL 8.0 + Maven（WAR）
> **运行环境**：JDK 8 / Tomcat 9.0 / MySQL 8.0
> **架构**：MVC 分层（entity / dao / servlet / filter / util）
> **仓库标签**：`v0.1` 需求冻结 → `v1.0` 答辩验收版本（含第 1 轮评语整改、Tomcat 端到端实测、36 条浏览器端 UI 逐条点检与 BUG-003～BUG-009 修复）

---

## 一、系统功能

### 1. 教师端
| 功能 | 说明 |
|---|---|
| 成绩录入 | 选择「班级 + 课程 + 考试类型」，整班学生一次提交；已录入的分数自动回填，可直接修改覆盖 |
| 成绩统计 | 参考人数、平均分、最高分、最低分、及格率、优秀率、五档分数段分布图、成绩排名表（五档标准见下） |
| 权限范围 | 教师只能录入/统计自己任教的课程（`course.teacher_id`） |

### 2. 学生端
| 功能 | 说明 |
|---|---|
| 我的成绩 | 各科分数、等级、学分 |
| 个人统计 | 平均分、及格率（及格科目/总科目）、班级排名、学分加权均分 |
| 班级对比 | 每门课与「本班该科平均分」的差值（+ / -） |

### 3. 管理员端
| 功能 | 说明 |
|---|---|
| 控制台 | 班级数、教师数、学生数、课程数、全校及格率、最近录入的 10 条成绩 |
| 班级管理 | 班级增 / 删 / 改，指定班主任 |
| 课程管理 | 课程增 / 删 / 改，指定授课教师与学分 |
| 用户管理 | 按角色与姓名/账号/学号/手机号关键字筛选；教师 / 学生 / 管理员账号的创建、删除、密码重置（重置为 123456）；账号重复与必填缺失均服务端校验 |

### 4. 公共
- 首页（角色功能引导）、登录、学生自助注册、退出登录
- 登录状态校验与角色越权拦截（Filter）
- 全站 UTF-8 中文编码（Filter）

### 5. 五档分数段与等级标准（与需求、数据库触发器一致）

| 档位 | 等级 | 分数区间 | 及格 | 获得学分 |
|---|---|---|---|---|
| 1 | 优秀 | 90 ~ 100（含 100） | 是 | 课程全额学分 |
| 2 | 良好 | 80 ~ 89 | 是 | 课程全额学分 |
| 3 | 中等 | 70 ~ 79 | 是 | 课程全额学分 |
| 4 | 及格 | 60 ~ 69 | 是 | 课程全额学分 |
| 5 | 不及格 | 0 ~ 59（含 0、59.99；空值按 0 分容错） | 否 | 0.0 |

> 完整业务规则与边界值判定表见 `docs/需求/需求规格说明书.md` 第 3.5 节；等级与学分由 `db/schema.sql` 中的触发器自动派生。

---

## 二、目录结构（按课程设计方案「仓库目录与必备文件」组织）

```
ClassScoreManager/
├── README.md                     题目与抽题编号、技术栈、运行步骤、数据库初始化、目录说明、AI 工具声明
├── AI_LOG.md                     AI 协作记录（时间/工具/目的/提示要点/产出摘要/采纳与修改）
├── .gitignore                    排除编译产物、IDE 配置、本地密钥与临时文件
├── pom.xml                       Maven 配置（war 打包，finalName=ClassScoreManager）
├── database_init.sql             一键建库脚本（与 db/database_init.sql 内容一致，兼容根目录路径）
├── db/
│   ├── database_init.sql         一键建库 + 建表 + 函数/触发器/存储过程 + 演示与边界数据（推荐）
│   ├── init_all.sql              与 database_init.sql 内容一致（一键初始化）
│   ├── schema.sql                仅 DDL：4 张表 + 2 函数 + 3 触发器 + 2 存储过程
│   ├── data.sql                  仅 DML：100 条成绩（含 10 条边界值 + 1 条空值）与自检查询
│   ├── demo_boundary_cases.sql   可选演示脚本：具名学生 A/B/C 跨课程边界场景与触发器复核（第 2 轮评语整改新增）
│   └── db.properties.example     数据库连接配置模板（本地复制为 db.properties，不入库）
├── docs/
│   ├── 需求/
│   │   └── 需求规格说明书.md       系统边界、五档分数段规则、角色权限、用例、FR/NFR、验收标准、版本演进
│   ├── 设计/
│   │   ├── 架构设计说明书.md       分层图（Mermaid + 文字版）、模块图、部署图、ADR-001~006、代码一致性核对
│   │   ├── 数据库设计说明书.md     E-R 图、4 表字段、CHECK/触发器/存储过程、索引与查询匹配、边界数据
│   │   ├── 接口清单.md             11 个 Servlet 路由：路径、参数、返回、错误码
│   │   └── 第2轮评语整改对照表.md  12 条评语逐条事实核对、处置与本轮改动清单
│   └── 测试/
│       ├── 测试用例集.md           主流程与异常路径成对设计
│       ├── 测试报告.md             62 项实测记录（页面 36 + 管理员端专项 2 + 数据库 4 + 端到端 20），含逐条点检明细
│       └── 缺陷登记与回归记录.md    缺陷台账与回归记录模板
├── deploy/
│   └── start-class-score.bat     Windows 一键启动（MySQL + Tomcat + 浏览器）
└── src/main/
    ├── java/com/score/
    │   ├── entity/               User / Clazz / Course / Score / ScoreRow / StatResult
    │   ├── dao/                  UserDAO / ClassDAO / CourseDAO / ScoreDAO
    │   ├── servlet/              LoginServlet / RegisterServlet / LogoutServlet
    │   │                         TeacherScoreServlet / ScoreSaveServlet / TeacherStatServlet
    │   │                         StudentScoreServlet
    │   │                         AdminDashboardServlet / ClassServlet / CourseServlet / UserServlet
    │   ├── filter/               EncodingFilter / LoginFilter
    │   └── util/                 DBUtil / MD5Util
    └── webapp/
        ├── WEB-INF/web.xml
        ├── css/style.css         全站样式（含纯 CSS 柱状图）
        ├── index.jsp             公开首页
        ├── login.jsp / register.jsp
        ├── pages/common/         header.jspf / footer.jspf（统一骨架）
        ├── pages/teacher/        scoreInput.jsp / statistics.jsp
        ├── pages/student/        myScore.jsp
        └── pages/admin/          dashboard.jsp / classManage.jsp / courseManage.jsp / userManage.jsp
```

---

## 三、数据库设计（库名 `class_score_db`）

| 表 | 说明 | 关键字段 |
|---|---|---|
| `class` | 班级 | cls_id, cls_name, grade, teacher_id |
| `user` | 用户（role：0 管理员 / 1 教师 / 2 学生） | uid, username, password(MD5), real_name, role, student_no, class_id |
| `course` | 课程 | cid, course_name, credit, teacher_id |
| `score` | 成绩（核心表） | sid, student_id, course_id, score, exam_type, grade_level（触发器派生）, earned_credit（触发器派生）；唯一键 `(student_id, course_id, exam_type)`，CHECK 值域 `0~100` |

**数据库侧业务规则**：`fn_score_grade()` 计算五档等级，`fn_score_credit()` 计算获得学分；`trg_score_before_insert` / `trg_score_before_update` 自动写入派生列，`trg_course_after_update` 在学分变更时联动刷新；`sp_class_course_stat()` 用于复核统计口径，`sp_recalc_all_score_derived()` 用于批量回填。

**核心统计 SQL**

```sql
-- 平均分
SELECT AVG(score) FROM score WHERE course_id=? AND student_id IN (该班学生);

-- 及格率
SELECT SUM(CASE WHEN score >= 60 THEN 1 ELSE 0 END) / COUNT(*) FROM score WHERE ...;

-- 班级排名（按平均分降序）
SELECT student_id, AVG(score) a FROM score s JOIN user u ON s.student_id=u.uid
WHERE u.class_id=? GROUP BY student_id ORDER BY a DESC;
```

> 唯一键 `uk_stu_course` 让「录入」用一条 `INSERT ... ON DUPLICATE KEY UPDATE` 完成新增与修改，不会产生重复成绩。

---

## 四、部署运行

> 前置条件：已安装 JDK 8、Tomcat 9、MySQL 8.0，并将 MySQL 的 `bin` 目录加入 PATH（或使用完整路径）。

### 方式一：一键脚本（Windows）
1. 打开 `deploy\start-class-score.bat`，把开头的 `JAVA_HOME`、`CATALINA_HOME`、`MYSQL_HOME` 改成你的实际安装路径；
2. 双击运行，自动启动 MySQL、Tomcat 并打开浏览器。

### 方式二：手动部署
```bash
# 1. 初始化数据库（只需一次；账号密码按你的 MySQL 实际情况调整）
mysql -h 127.0.0.1 -u root -p --default-character-set=utf8mb4 < db/database_init.sql

# 2. 打包
mvn clean package -DskipTests

# 3. 部署：把 target/ClassScoreManager.war 复制到 %TOMCAT_HOME%\webapps\
# 4. 启动 Tomcat（bin\startup.bat 或 catalina.bat run）
```

访问地址：**http://localhost:8080/ClassScoreManager/**

> 数据库连接配置**不写在源码中**：复制 `db/db.properties.example` 为 `db/db.properties` 并填写本机 MySQL 口令（该文件已加入 `.gitignore`，不入库）；也可设置环境变量 `DB_URL` / `DB_USER` / `DB_PASSWORD` 覆盖。`DBUtil` 按「环境变量 → 系统属性 `db.config` → `$CATALINA_HOME/conf/db.properties` → classpath `db.properties`」的优先级读取。如本机开启 MySQL 二进制日志，建库前先执行 `SET GLOBAL log_bin_trust_function_creators = 1;`。

### 方式三：IDEA
1. `File → Open` 选择 `pom.xml`，等依赖下载完
2. Maven 面板点「Reload All Maven Projects」
3. 配置 SmartTomcat：Context Path 填 `/ClassScoreManager`，端口 8080（需先停掉命令行 Tomcat）
4. Run 后访问上面的地址

---

## 五、测试账号（密码均为 123456）

| 角色 | 账号 | 说明 |
|---|---|---|
| 管理员 | `admin` | 全部后台功能 |
| 教师 | `teacher1` | 张明远，任教高等数学 / 数据结构 / Java程序设计 |
| 教师 | `teacher2` | 李文静，任教大学英语 / 计算机网络 |
| 学生 | `stu230101` | 张伟，计算机2301班 |
| 学生 | `stu230201` | 徐明，软件工程2302班 |

演示数据规模：2 个班级、3 名教师、20 名学生、5 门课程、100 条成绩（含 10 条边界值 `100 / 90 / 89.99 / 80 / 79.99 / 70 / 69.99 / 60 / 59.99 / 0` 与 1 条 `NULL` 空值，用于验证五档分段、等级与学分派生触发器；详见 `db/data.sql` 与数据库设计说明书第九节）。

---

## 六、页面清单

| 角色 | URL |
|---|---|
| 首页 | `/ClassScoreManager/` |
| 登录 / 注册 | `/login.jsp`、`/registerServlet` |
| 教师-成绩录入 | `/teacher/scoreInputServlet` |
| 教师-成绩统计 | `/teacher/statServlet` |
| 学生-我的成绩 | `/student/myScoreServlet` |
| 管理员-控制台 | `/admin/dashboardServlet` |
| 管理员-班级 / 课程 / 用户 | `/admin/classServlet`、`/admin/courseServlet`、`/admin/userServlet?role=2` |

---

## 七、实现要点

1. **MVC 分层**：JSP 只负责展示，Servlet 收参数与转发，DAO 封装 JDBC，实体在各层之间传递。
2. **批量录入**：表单用同名的 `studentId[] / scoreValue[]` 提交，后端按索引配对，逐条校验 0~100，空值跳过。
3. **自动新增/修改**：`INSERT ... ON DUPLICATE KEY UPDATE` 依赖唯一键实现 upsert。
4. **统计在内存完成**：一次查出该班该课全部成绩，再在 Java 里算平均分、及格率、分数段与排名，避免多条 SQL。
5. **权限控制**：`LoginFilter` 按 URL 前缀（`/teacher/`、`/student/`、`/admin/`）校验 `session` 中的角色，未登录跳登录页，越权返回 403。
6. **密码安全**：MD5 摘要存储，登录时对明文做 MD5 再比对。
7. **纯 CSS 图表**：柱状图用 `flex` 布局 + 高度百分比实现，不依赖 ECharts/CDN，断网也能正常显示。

---

## 八、常见问题

| 现象 | 处理 |
|---|---|
| 页面 500，控制台报 `Communications link failure` | MySQL 没启动，运行启动脚本或 `mysqld --defaults-file=...` |
| 登录提示账号密码错误 | 确认数据库已执行 `database_init.sql`（密码为 123456 的 MD5） |
| 中文乱码 | 确认 `EncodingFilter` 生效、数据库为 `utf8mb4`、连接串带 `characterEncoding=utf8` |
| 教师登录后看不到课程 | 该教师没有任教课程时系统会自动展示全部课程，可用 admin 在「课程管理」里指派 |
| 8080 端口被占用 | 先关掉已有 Tomcat 进程，或改 `conf/server.xml` 的 Connector 端口 |
| 创建函数报 `log_bin_trust_function_creators` 错误 | 执行 `SET GLOBAL log_bin_trust_function_creators = 1;` 后重跑 `db/database_init.sql` |

---

## 九、课程文档索引

| 文档 | 路径 | 主要用途 |
|---|---|---|
| 需求规格说明书 | `docs/需求/需求规格说明书.md` | 边界、角色、用例、FR/NFR、验收标准、版本演进 |
| 架构设计说明书 | `docs/设计/架构设计说明书.md` | 分层图、模块图、部署图、ADR、安全模型 |
| 数据库设计说明书 | `docs/设计/数据库设计说明书.md` | E-R 图、表结构、索引与查询匹配、核心 SQL、扩展性 |
| 接口清单 | `docs/设计/接口清单.md` | 11 个 Servlet 路由的路径、参数、返回与错误码 |
| 测试用例与报告 | `docs/测试/` | 测试用例集（42 条）、测试报告（62 项实测、逐条明细）、缺陷登记与回归记录（10 条全关闭） |
| 数据库脚本 | `db/database_init.sql`、`db/schema.sql`、`db/data.sql` | 一键建库、DDL/函数/触发器/存储过程、演示与边界数据（根目录 `database_init.sql` 与 `db/init_all.sql` 为兼容副本） |
| AI 使用日志 | `AI_LOG.md` | L2 实质性协作的六要素逐条记录与未采纳建议说明 |

## 十、AI 工具使用声明

依据《Java EE及高级开发课程设计设计方案》第七部分「AI 友好型教学组织」与表 9「AI 使用分级规范」，声明如下：

1. **所用工具**：Deepseek、WorkBuddy 等。
2. **L1 自由使用范围**：代码补全、语法与 API 查询、报错解释、注释与文档润色、单元测试骨架生成——无需逐条记录。
3. **L2 须声明范围**：需求拆解与用例补全、架构方案比选、数据库与接口设计草案、核心业务规则与算法生成、文档撰写——已按「时间、工具、目的、提示要点、产出摘要、采纳与修改情况」六要素在 `AI_LOG.md` 逐条留痕，并写明未采纳建议及原因。
4. **L3 禁止情形自查**：未整包提交 AI 生成的现成项目；未伪造运行结果、测试数据与缺陷记录；未照读 AI 生成的答辩陈述与问答脚本；未隐瞒工具使用情况。
5. **答辩核查**：所有实质性 AI 协作均可通过 `AI_LOG.md` 与 Git 提交记录核对，本人可对提交代码的调用链、设计取舍与修改理由作出解释。

---

## 十一、提交信息规范

采用 `类型(范围): 改动说明` 格式，单次提交聚焦一件事，便于平台与评委按提交历史追溯变更：

| 类型 | 用途 | 示例 |
|---|---|---|
| `feat` | 新增功能或数据库业务规则 | `feat(数据库): 增加成绩等级与学分派生触发器` |
| `fix` | 修复缺陷或补齐文档缺漏 | `fix(需求): 补全系统边界表与五档分数段标准` |
| `docs` | 文档与日志更新 | `docs: 补全抽题编号 J-4A 与 AI_LOG 明细` |
| `refactor` | 不改变外部行为的结构调整 | `refactor(dao): 统一 PreparedStatement 资源关闭` |
| `chore` | 构建、配置与脚本维护 | `chore: 外置数据库连接配置并更新 .gitignore` |

> 说明：早期通过 GitHub 网页上传产生的 `Update README.md`、`Add files via upload` 属于网页端默认信息；自第 1 轮评语整改起，所有提交均按上述规范执行，并在提交说明中标注修改范围（如「补充需求文档 V1.1」「修复数据库触发器」）。
>
> **第 2 轮评语整改**：按「提交注明影响的业务功能」与「功能/文档/测试分批次提交」两条建议，提交信息统一追加需求条目，例如
> `perf(学生端): 班均分批量查询复用（需求 2.2.1 序号 10 / FR-12）`、
> `fix(班级管理): 删除含学生的班级前置校验（FR-14 / BUG-010）`、
> `docs: 第 2 轮评语逐条核对与接口/数据库文档对齐`、
> `test(管理员端): 补 TC-AM-04/05 执行记录与 BUG-010 回归（FR-14）`；
> 四个批次分别对应功能开发、缺陷修复、文档修改与测试验证，便于按阶段追溯。逐条核对见 `docs/设计/第2轮评语整改对照表.md`。
