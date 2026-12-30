# AI_LOG — AI 辅助开发记录

| 项目 | 内容 |
|---|---|
| 仓库 | `javaee-cd-2026-24110741108-zengyinhuan`（线上地址：https://github.com/huanhuan9191/javaee-cd-2026-24110741108-zengyinhuan） |
| 抽题编号 | `J-4A`（问卷星抽题记录） |
| 项目名称 | 班级学生成绩管理系统（ClassScoreManager） |
| 技术栈 | Servlet 4.0 + JSP + JSTL + JDBC + MySQL 8.0 + Maven（WAR） |
| 记录口径 | 按《Java EE及高级开发课程设计设计方案》表 3、表 9 与《考核内容及评分要点》表 3、表 14 逐条记录六要素：时间、工具、目的、提示要点、产出摘要、采纳与修改情况 |
| 最后更新 | 2026-12-28（第 1 轮评语整改后补入 AI-17～AI-20） |

## 一、记录说明与合规声明（回应第 1 轮评语）

1. **核心声明**：**本人在需求拆解、架构方案比选、数据库与接口设计草案、核心业务规则讨论及文档撰写中确实使用了 AI 辅助**，未出现「未使用 AI 辅助核心部分」的情形，故不适用「未使用 AI」的豁免声明。所用工具为 **Deepseek** 与 **WorkBuddy（Claude）**，均在 `README.md` 第十节如实声明。
2. **明细表非空说明**：第三节「AI 协作记录明细」为完整明细表，共 **20 条（AI-01～AI-20）**，逐条给出时间、工具、目的、提示要点、产出摘要、采纳与人工修改（含未采纳建议及原因）；其中 AI-17～AI-20 为本轮按平台第 1 轮评语整改的实质协作记录。
3. **记录范围**：L2「须声明」级别的实质性 AI 协作逐条记录；L1「自由使用」（代码补全、语法与 API 查询、报错解释、注释润色、单元测试骨架）无需逐条记录，所用工具已在 `README.md` 声明。
4. **补录口径**：AI-01～AI-16 为依据仓库现存代码与早期实验记录**补录整理**的历史协作，工具列统一写为「Deepseek / WorkBuddy（补录口径）」；如个人对话记录与本表细节不一致，**以实际对话与提交记录为准**。AI-17～AI-20 为 2026-12-28 当日实际协作的即时记录。
5. **核对依据**：数据库结构以 `db/schema.sql`、`db/database_init.sql`、业务规则以 `src/main/java/com/score/servlet/` 与 `dao/` 的实际实现为准；每条记录均对应仓库中可定位的文件，供答辩时逐条核对。
6. **安全约束**：AI 生成内容不包含真实学生成绩、真实姓名与敏感个人信息；演示数据均为虚构；数据库账号密码仅用于本地教学环境。
7. **禁止情形自查**：未整包提交 AI 生成的现成项目；未伪造运行截图、测试数据与提交时序；未由 AI 代写答辩陈述与问答脚本照读；未隐瞒工具使用情况。

## 二、AI 使用分级规范（依据《设计方案》表 9）

| 级别 | 适用范围 | 留痕要求 | 本仓库对应情况 |
|---|---|---|---|
| L1 自由使用 | 代码补全、语法与 API 查询、报错解释、注释与文档润色、单元测试骨架生成 | 无需逐条记录，但须在 `README.md` 声明所用工具 | 已在 `README.md` 第十节声明 |
| L2 须声明 | 架构方案比选、需求拆解与用例补全、数据库与接口设计草案、核心业务规则与算法生成、重构方案 | 本文件逐条记录六要素 | 见第三节 AI-01～AI-27 |
| L3 禁止 | 整包提交 AI 生成的完整项目；伪造运行结果、测试数据与缺陷记录；由 AI 代写答辩陈述与问答脚本并照读；隐瞒工具使用 | — | 无此类情形 |

## 三、AI 协作记录明细（六要素）

| 编号 | 时间 | 工具 | 目的 | 提示要点 | 产出摘要（对应文件） | 采纳与修改情况（含未采纳建议及原因） |
|---|---|---|---|---|---|---|
| AI-01 | 2026-11 | Deepseek / WorkBuddy（补录口径） | 需求规划与角色边界梳理 | 依据「班级学生成绩管理系统」目标，梳理教师/学生/管理员三类角色功能、技术栈与 MVC 分层方案，排除越界功能 | `README.md` 功能清单、目录结构、实现要点；`docs/需求/需求规格说明书.md` 系统边界与角色矩阵 | 采纳角色与功能清单；**未采纳**「增加选课排课、Excel 导出」建议，因超出课程题目边界且无对应数据表；人工核对角色权限与实际 Servlet 一致 |
| AI-02 | 2026-11 | Deepseek / WorkBuddy（补录口径） | 数据库表结构与演示数据设计 | 设计班级、用户、课程、成绩四张表，支持整班批量录入与「新增/修改」自动合并，给出 2 班 3 教师 20 学生 5 课程 100 条演示数据 | `database_init.sql`、`db/database_init.sql` | 采纳 4 表与 `uk_stu_course(student_id,course_id,exam_type)` 唯一键、MD5 初始密码 `e10adc3949ba59abbe56e057f20f883e`、公式生成 52~99 分样本；**未采纳**「添加物理外键与 CHECK 约束」建议，为保持教学简化与初始化顺序灵活，改由应用层保证，已在 `docs/设计/数据库设计说明书.md` 说明代价 |
| AI-03 | 2026-11 | Deepseek / WorkBuddy（补录口径） | Maven 工程骨架与 Web 配置 | 生成 Servlet 4.0 / JSP API / JSTL / MySQL Connector 8.0.30、JDK 8 编译配置及 UTF-8 web.xml | `pom.xml`、`src/main/webapp/WEB-INF/web.xml` | 采纳 `provided` 作用域与 JSP 编码配置、30 分钟会话超时；核对依赖版本与 Tomcat 9 兼容 |
| AI-04 | 2026-11 | Deepseek / WorkBuddy（补录口径） | 基础工具层 | 生成 JDBC 连接工具与 MD5 摘要工具，统一 `utf8` 与 `Asia/Shanghai` 时区 | `util/DBUtil.java`、`util/MD5Util.java` | 采纳连接与资源关闭封装；**未采纳**「引入 HikariCP 连接池」建议，因课程环境以单机演示为主，保留每次新建连接的简化实现并在 ADR/扩展章节记录生产化方向 |
| AI-05 | 2026-11 | Deepseek / WorkBuddy（补录口径） | 实体与 VO 层 | 生成 6 个 POJO/VO，含关联字段与等级/及格率/柱状图百分比计算方法 | `entity/User.java`、`Clazz.java`、`Course.java`、`Score.java`、`ScoreRow.java`、`StatResult.java` | 采纳 `Score.getLevel()` 五档分段与 `StatResult.getBarPercents()` 以最大人数为 100% 归一化；人工核对公式与统计口径一致 |
| AI-06 | 2026-11 | Deepseek / WorkBuddy（补录口径） | 数据访问层 | 生成 4 个 DAO，封装参数化 PreparedStatement、try-with-resources 与 `INSERT ... ON DUPLICATE KEY UPDATE` upsert | `dao/UserDAO.java`、`ClassDAO.java`、`CourseDAO.java`、`ScoreDAO.java` | 采纳参数化 SQL 与一次查询内存聚合统计方案；**未采纳**「拆分为多条聚合 SQL」建议，避免重复扫描与条件不一致（见 ADR-002）；人工核对 `classRank`、`classCourseAvg`、`globalPassRate` 口径 |
| AI-07 | 2026-11 | Deepseek / WorkBuddy（补录口径） | 公共过滤器与安全拦截 | 生成统一 UTF-8 编码过滤器与按 URL 前缀的登录/角色权限过滤器 | `filter/EncodingFilter.java`、`filter/LoginFilter.java` | 采纳公开路径白名单、`/admin/`、`/teacher/`、`/student/` 越权返回 403、未登录跳转 `login.jsp?msg=timeout`；**未采纳**「引入 Spring Security」建议，避免框架屏蔽 Filter 原理（见 ADR-004） |
| AI-08 | 2026-11 | Deepseek / WorkBuddy（补录口径） | 认证与注册流程 | 生成登录按角色分流、退出登录、学生自助注册（固定 role=2，账号唯一性校验） | `servlet/LoginServlet.java`、`LogoutServlet.java`、`RegisterServlet.java` | 采纳 Session 写入 `loginUser`、30 分钟有效期；人工限定教师/管理员账号仅由后台创建，阻塞前端提权 |
| AI-09 | 2026-11 | Deepseek / WorkBuddy（补录口径） | 教师端业务规则 | 生成整班成绩录入页与批量保存：按班级+课程+考试类型回填已有分数、数组下标配对、0~100 校验、空值跳过；单科统计与排名 | `servlet/TeacherScoreServlet.java`、`ScoreSaveServlet.java`、`TeacherStatServlet.java` | 采纳教师仅见任教课程（无任教课程时降级展示全部课程便于演示）、考试类型默认「期末」、保存后重定向带回 `saved/skipped`；**未采纳**「用事务批量回滚」建议，教学规模下逐条 upsert 可定位单条非法值，事务改造列入扩展建议 |
| AI-10 | 2026-11 | Deepseek / WorkBuddy（补录口径） | 学生端统计规则 | 生成「我的成绩」：各科分数/等级/学分、平均分、及格率、班级排名与班均分差值 | `servlet/StudentScoreServlet.java` | 采纳排名按个人平均分降序、学分加权 `weighted/creditSum`；人工修正未分班时排名显示 `--`（rank=0）的边界处理 |
| AI-11 | 2026-11 | Deepseek / WorkBuddy（补录口径） | 管理员端维护功能 | 生成控制台总览与班级/课程/用户增改删、密码重置（123456） | `servlet/AdminDashboardServlet.java`、`ClassServlet.java`、`CourseServlet.java`、`UserServlet.java` | 采纳最近 10 条成绩、全校及格率、`action=delete/reset` 分支与操作结果提示；核对删除关联数据时的提示信息 |
| AI-12 | 2026-11 | Deepseek / WorkBuddy（补录口径） | 视图层与样式 | 生成 JSP 页面与全站样式，含 `header.jspf`/`footer.jspf` 统一骨架、按角色渲染导航、纯 CSS 五档分数段柱状图 | `webapp/index.jsp`、`login.jsp`、`register.jsp`、`pages/**/*.jsp`、`css/style.css` | 采纳纯 CSS 图表（不依赖 CDN）；**未采纳**「引入 ECharts CDN」建议，避免断网环境下图表空白（见 ADR-005）；核对 JSTL/EL 取值与 request 属性名一一对应 |
| AI-13 | 2026-11 | Deepseek / WorkBuddy（补录口径） | 部署脚本与排错说明 | 生成 Windows 一键启动脚本（MySQL 3306 + Tomcat 8080 + 浏览器）与常见问题排错表 | `deploy/start-class-score.bat`、`README.md` 第八节 | 采纳脚本框架与 500/乱码/端口占用排错表；人工将 `JAVA_HOME`/`CATALINA_HOME`/`MYSQL_HOME` 改为本机实际路径 |
| AI-14 | 2026-12-28 | Deepseek / WorkBuddy（补录口径） | 仓库文档核查与补全 | 依据仓库源码逆向梳理，补生成 AI_LOG、需求文档、架构与数据库文档 | `AI_LOG.md` 与需求、架构、数据库文档（本轮已重组至 `docs/需求`、`docs/设计`） | 逐文件核对类名、URL、表字段、约束与业务规则，禁止虚构未实现功能；按老师仓库目录规范完成结构重组 |
| AI-15 | 2026-12-28 | Deepseek / WorkBuddy（补录口径） | 按老师模板重组文档与 A 档要素补齐 | 依据《Java EE及高级开发课程设计设计方案》表 3、表 9 与《考核内容及评分要点》表 2、表 3、表 6，将文档重组到规定目录并补齐用例图、ADR、接口错误码与六要素 AI 日志 | `docs/需求/需求规格说明书.md`、`docs/设计/架构设计说明书.md`、`docs/设计/数据库设计说明书.md`、`docs/设计/接口清单.md`、`AI_LOG.md`、`README.md` | 采纳目录规范与六要素日志格式；**未采纳**「直接填写实测通过结论」建议，因本机未执行完整测试，测试文档仅提供用例与空白执行记录表，避免触发 L3「伪造运行结果」红线 |
| AI-16 | 2026-12-28 | Deepseek / WorkBuddy（补录口径） | 测试文档与规范核验 | 按主流程与异常路径成对原则编写测试用例集，建立缺陷登记与回归记录模板，核验 `.gitignore` 与必备文件清单 | `docs/测试/测试用例集.md`、`docs/测试/测试报告.md`、`docs/测试/缺陷登记与回归记录.md`、`.gitignore` | 采用用例设计与记录模板，实测结果栏留空待本人执行填写；人工核对仓库文件齐全、未泄漏密钥与本地绝对路径 |
| AI-17 | 2026-12-28 15:20 | WorkBuddy（Claude） | 按第 1 轮评语补全需求边界与五档分段标准 | 读取平台第 1 轮评语与远端 `4090f44` 文档，将系统边界表拆为 16 项纳入范围 + 8 项不纳入范围 + 教学简化边界；在 3.5 节补充优秀/良好/中等/及格/不及格的精确分数区间、边界判定表与统计口径 | `docs/需求/需求规格说明书.md`（v1.1，2.2、3.5、5.1、八节） | 采纳分模块表格与左闭右开区间；人工核对 `Score.getLevel()`、`ScoreDAO.statByClassCourse()` 与 `fn_score_grade()` 三方口径一致，并修正用例图 `useCaseDiagram` 为非标准语法的 `flowchart LR` |
| AI-18 | 2026-12-28 15:25 | WorkBuddy（Claude） | 修复分层架构 Mermaid 渲染并核对 11 Servlet / 4 DAO | 将含中文括号与 `<br/>` 的 Mermaid 节点改为引号包裹的标准语法；新增文字版分层说明与「文档—代码一致性核对表」，按 `src/main/java` 实际类与 `@WebServlet` 注解逐一核对 | `docs/设计/架构设计说明书.md`（v1.1，1.1～1.7、ADR-006、七节） | 采纳图表修复与文字版兜底；**未采纳**「直接删除 Mermaid 图只留文字」建议，因平台与 GitHub 均支持标准 Mermaid，保留图表并同时给文字版；人工执行 `find`/`grep` 核实 11 Servlet、4 DAO、6 Entity、2 Filter、2 Util 全部一致 |
| AI-19 | 2026-12-28 15:34 | WorkBuddy（Claude） | 补充 score 表等级/学分触发器、存储过程与边界演示数据 | 在 `score` 表增加 `grade_level`、`earned_credit` 派生列与 `chk_score_range` CHECK，编写 2 个函数、3 个触发器、2 个存储过程，在 `data.sql` 覆盖满分/零分/五档临界/空值共 11 条边界数据 | `db/schema.sql`、`db/data.sql`、`db/database_init.sql`、`db/init_all.sql`、根目录 `database_init.sql`、`docs/设计/数据库设计说明书.md`（v1.1） | 采纳触发器与存储过程方案；**未采纳**「用存储过程替代 Java 统计主流程」建议，维持 ADR-002；本机 MySQL 8.0.29 实测发现表/过程排序规则冲突（1267）与 CHECK 生效情况，人工统一 4 表 `COLLATE=utf8mb4_unicode_ci` 后复测通过（100 条成绩、五档 2/2/2/2/2、边界值全对） |
| AI-20 | 2026-12-28 15:45 | WorkBuddy（Claude） | 补全抽题编号、提交规范与 AI_LOG 明细 | 核对用户提供的问卷星抽题编号 `J-4A`，修复 README 中 `javaee-cd-2025` 旧命名、孤行与笔误，补充提交信息规范与五档标准；在 AI_LOG 开头添加核心声明并补入本轮 4 条明细 | `README.md`、`AI_LOG.md`、`docs/测试/测试报告.md` | 采纳并人工确认所有工具名称、时间与文件定位；**未采纳**「重写历史提交信息并 force push」建议，避免破坏已推送提交号与平台评语快照的对应关系，改为后续提交严格执行规范格式 |
| AI-21 | 2026-12-28 16:20 | WorkBuddy（Claude） | 本地部署实测并修复实测发现的 3 个缺陷 | 在本机 Tomcat 9.0.117 + JDK 8 + MySQL 8.0.29 部署 WAR，用带会话的 HTTP 请求逐项验证登录分流、整班保存、统计、越权拦截；针对实测现象修复：学生端差值浮点尾数（改用 `BigDecimal` 保留 1 位小数）、接口清单/用例与登录失败实现不一致、教师可改 `courseId` 越权写库（新增服务端课程归属校验返回 403） | `servlet/StudentScoreServlet.java`、`pages/student/myScore.jsp`、`servlet/ScoreSaveServlet.java`、`servlet/TeacherStatServlet.java`、`docs/测试/测试报告.md`（第八节 E2E-01～E2E-20）、`docs/测试/缺陷登记与回归记录.md`（BUG-003～BUG-005）、`docs/设计/接口清单.md`、`docs/设计/架构设计说明书.md`、`docs/需求/需求规格说明书.md` | 采纳实测驱动修复；**未采纳**「直接改文档声称 `fmt:formatNumber` 可用」建议，定位为 `javax.servlet:jstl:1.2` 在 Tomcat 9.0.117 下未按 pattern 生效后改为服务端格式化；所有 E2E 结果均为本机真实返回，未覆盖的注册 POST、管理端增删改与浏览器 UI 细节已在报告中标为待本人补测 |
| AI-22 | 2026-12-28 16:40 | WorkBuddy（Claude） | 制作答辩 PPT 与答辩准备材料 | 按《考核大纲》10 分钟流程（开场 0:40 / 陈述 3 分钟 / 演示 2 分 20 秒 / 质询 4 分钟）与第 1 轮评语整改闭环，生成 12 页答辩 PPT、演示操作脚本、质询自测题与答辩前检查清单 | `E:/code/答辩材料/`（PPT、演示脚本、质询题库、检查清单，独立于仓库） | 采纳「要点卡 + 操作步骤 + 自测题」形式；**未采纳**「逐字稿照读」建议，因《设计方案》表 9 L3 明确禁止由 AI 代写答辩陈述并照读，故只提供提纲与证据定位，口头表达与追问应答由本人组织 |
| AI-23 | 2026-12-28 20:00 | WorkBuddy（Claude） | 浏览器端 36 条 UI 细项逐条点检与缺陷修复 | 用 Edge 159 无头浏览器经 CDP 建独立 Cookie 上下文，按 `测试用例集.md` TC-01～TC-36 逐条真实渲染、表单交互、SQL 复算核对；针对实测现象修复：分数框 `step=0.5` 拦截五档临界值保存（改 0.01）、班级/课程必填服务端校验、用户关键字参数化筛选与重名前置校验（消除 500 异常报告泄露堆栈）；同步修正差值精度与未分班排名显示的文档表述，并把 36 条逐条证据填入测试报告第二节 | `pages/teacher/scoreInput.jsp`、`servlet/ClassServlet.java`、`servlet/CourseServlet.java`、`servlet/UserServlet.java`、`dao/UserDAO.java`、`pages/admin/*.jsp`、`docs/测试/测试报告.md`（第二节 2.1 明细）、`docs/测试/测试用例集.md`、`docs/测试/缺陷登记与回归记录.md`（BUG-006～BUG-009、R-04）、`docs/需求/需求规格说明书.md`、`docs/设计/接口清单.md`、`README.md` | 采纳实测驱动修复；**未采纳**「把断言放宽直接判通过」建议，定位为真实缺陷后修代码/修文档并逐条回归；所有证据均为本机真实返回，未伪造任何通过结论 |
| AI-24 | 2026-12-30 09:30 | WorkBuddy（Claude） | 第 2 轮评语逐条事实核对与整改对照表 | 针对评语提到的 `AdminScoreServlet`、需求 2.2.1 序号 5、`TeacherScoreServlet.java` 第 134 行 `conflict`、`StudentScoreServlet` 第 87 行、数据库设计 3.2 节 `update_time`/`modify_time`、API-07 编号等，逐一 grep 源码、文档与数据库字段，区分「真实问题」与「AI 评语推断不准」；再按 12 条建议给出核对结论与处置 | 新增 `docs/设计/第2轮评语整改对照表.md`；`docs/设计/架构设计说明书.md` 1.7 补「评语—真实实现」映射 | **未采纳**「照评语新建 `AdminScoreServlet` 并实现 `calculateStatistics()`」：该文件不存在、需求序号 5 实为教师录入页，统计已由 `TeacherStatServlet` + `ScoreDAO.statByClassCourse()` 实现（序号 7 / FR-09），且需求 2.2.2 明确不纳入越界功能；改为补充映射说明便于老师复核 |
| AI-25 | 2026-12-30 10:00 | WorkBuddy（Claude） | 班级平均分查询复用与删除班级缺陷修复 | 按评语「未缓存班级平均分导致重复查询」的实质诉求，把 `StudentScoreServlet` 循环内逐门课调用 `classCourseAvg()` 的 N+1 查询改为一次分组查询取回 Map 复用；补测 TC-AM-04 时发现 `ClassDAO.delete()` 未校验班级下学生，会产生孤儿学生，补前置校验与页面提示 | `dao/ScoreDAO.java`（`classCourseAvgMap`）、`servlet/StudentScoreServlet.java`、`dao/ClassDAO.java`（`countStudents`）、`servlet/ClassServlet.java`、`pages/admin/classManage.jsp`、`docs/设计/数据库设计说明书.md`（查询模式表）、`docs/设计/接口清单.md`（API-07 依赖与 API-09 映射）、`docs/需求/需求规格说明书.md`（FR-14 / UC-08） | 采纳优化方向但**未采纳**评语建议的方法名 `getClassAvgScore(courseId, clazzId)`：现有 `classCourseAvg` 已含考试类型维度，新增批量方法 `classCourseAvgMap` 才能保持统计口径一致；修复 BUG-010 后经本机 `mvn -o package` 编译、WAR 重新部署与 TC-AM-04/05 实测验证 |
| AI-26 | 2026-12-30 10:40 | WorkBuddy（Claude） | 可演示边界场景与文档一致性修正 | 核对发现 `db/data.sql` 已覆盖 100/0/60 分与五档临界值，故不改默认数据以免破坏既有实测证据，改为新增可选演示脚本（具名学生 A/B/C 跨课程场景 + 触发器派生复核 SQL）；同时修正核对中发现的 API-07 属性行为旧 `ScoreRow`/`weightedAvg` 模型、补 API-05「无 `conflict` 状态」注记、补 score 表时间字段命名注记 | 新增 `db/demo_boundary_cases.sql`；`db/data.sql`（注释）、`docs/设计/接口清单.md`（API-05/API-07）、`docs/设计/数据库设计说明书.md`（3.4 节注记与第五节查询模式）、`README.md`（提交规范） | **未采纳**「直接把三条用例写进 `db/data.sql` 覆盖已有行」：会改变均分/及格率等统计口径，导致测试报告既有证据数字与数据不符；改为独立可选脚本，答辩演示后重新执行 `db/database_init.sql` 即可恢复 |
| AI-27 | 2026-12-30 11:20 | WorkBuddy（Claude） | 管理员端班级管理专项补测与测试文档同步 | 按评语补 TC-AM-04（删除含学生的班级）、TC-AM-05（修改班主任）：部署修复版 WAR 后用 Edge 159 无头浏览器 CDP 独立上下文真实登录、真实表单 POST、读取 DOM 提示并用 SQL 复核；把逐条证据写入测试报告 2.2 节，同步用例集、缺陷登记（BUG-010 / R-05）、汇总口径 | `E:/code/_ui/checkAM.mjs`、`runAM.log`、`results.json`；`docs/测试/测试报告.md`（2.2 节、汇总 62 项、第四/五节）、`docs/测试/测试用例集.md`、`docs/测试/缺陷登记与回归记录.md` | **未采纳**「把两条用例直接补写为通过」：全部先真实执行再据实填写；TC-AM-04 首次执行暴露 BUG-010，修复并部署新 WAR 后完成 R-05 回归才记通过；累计 62 项实测、10 条缺陷全部关闭 |

## 四、AI 使用边界与人工把关

- **AI 承担**：样板代码（POJO/DAO/Servlet/JSP）初稿、SQL 与初始化数据、样式与静态页面、文档结构化撰写、排错建议。
- **人工承担**：需求取舍与功能范围确定、数据库主键/唯一键与统计口径决策、角色权限边界审定、本机环境部署与运行验证、最终提交内容审核、答辩陈述与质询应答。
- **未使用 AI**：未上传真实学生数据；未使用 AI 伪造运行截图、测试结论或提交时序；未引入未经验证的第三方 CDN 资源。
- **答辩可核查**：评委可随机指定 `AI_LOG` 中任一条目，要求说明提示要点、修改原因及代码/文档定位；本日志条目与仓库文件一一对应。

## 五、核对清单

| 核对项 | 结论 | 证据位置 |
|---|---|---|
| 六要素（时间/工具/目的/提示要点/产出摘要/采纳与修改）齐全 | 通过 | 第三节 AI-01～AI-27 |
| 含「未采纳建议及原因」记录 | 通过 | AI-01、AI-02、AI-04、AI-06、AI-07、AI-09、AI-12、AI-15、AI-18、AI-19、AI-20、AI-21、AI-22、AI-23、AI-24、AI-25、AI-26、AI-27 |
| 4 张表与 `db/schema.sql`、`db/database_init.sql` 字段一致 | 通过 | `db/schema.sql`、`db/database_init.sql`、`docs/设计/数据库设计说明书.md` |
| 11 个 Servlet 路由与 `LoginFilter` 前缀规则一致 | 通过 | `docs/设计/接口清单.md`、`docs/设计/架构设计说明书.md` 1.7 节 |
| 数据库触发器与需求 3.5 节五档分段标准一致 | 通过（本机 MySQL 8.0.29 实测） | `fn_score_grade()`、`fn_score_credit()`、`trg_score_before_insert/update`、`db/data.sql` |
| 密码存储为 32 位小写 MD5，登录时不存明文 | 通过 | `util/DBUtil.java`、`util/MD5Util.java` |
| 所有 JDBC 查询使用 PreparedStatement 参数化 | 通过 | `dao/*.java` |
| 成绩录入通过唯一键实现新增/修改合一 | 通过 | `ScoreDAO.saveOrUpdate()`、`uk_stu_course` |
| L1 工具已在 README 声明；无 L3 禁止情形 | 通过 | `README.md` 第十节、本文第一节 |

---
**声明**：本记录如实反映 AI 在本课程项目中的辅助范围。提交课程作业时，如教师要求提供对话截图或生成过程证据，应与本日志及提交记录一并归档。
