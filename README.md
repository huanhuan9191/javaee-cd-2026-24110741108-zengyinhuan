# 班级学生成绩管理系统 · Java EE 及高级开发课程设计

> 仓库命名：`javaee-cd-2026-24110741108-zengyinhuan`
> 姓名：曾银环　学号：24110741108　班级：24软工2班
> 课程：Java EE及高级开发课程设计（任课教师：骆霄）
> 来源：由本人前期选题仓库 `ClassScoreManager`（https://github.com/huanhuan9191/ClassScoreManager）迁移并按课程设计仓库规范补齐文档与脚本

---

## 一、题目信息与边界

| 项目 | 内容 |
|---|---|
| 题目名称 | 班级学生成绩管理系统 |
| 业务背景 | 面向高校教学班的成绩录入、统计与查询场景，替代分散的 Excel 台账，保证成绩唯一性与统计口径一致 |
| 核心角色 | 管理员、教师、学生（未登录访客仅可浏览首页与登录/注册） |
| 必备功能 | 登录与角色权限拦截、学生自助注册、教师按「班级+课程+考试类型」整班录入/覆盖成绩、教师成绩统计与排名、学生成绩查询与个人统计、管理员班级/课程/用户管理 |
| 主动放弃范围 | 不实现教务排课、学分审核、导入导出 Excel、消息通知；理由是课程设计聚焦成绩主流程与数据一致性，避免越界功能稀释设计深度 |

系统边界、用例与验收标准详见 [docs/需求/需求规格说明书.md](docs/需求/需求规格说明书.md)。

---

## 二、技术栈与运行环境

| 层次 | 技术 | 版本 |
|---|---|---|
| 视图 | JSP + JSTL + 纯 CSS 柱状图 | JSTL 1.2 |
| 控制 | Servlet | javax.servlet-api 4.0.1 |
| 过滤 | Filter（编码、登录与角色校验） | JavaEE 8 |
| 数据访问 | JDBC + MySQL Connector/J | 8.0.30 |
| 数据库 | MySQL | 8.0 |
| 构建 / 容器 | Maven（WAR） / Tomcat | Maven 3.8+ / Tomcat 9.0 |
| JDK | Java | 1.8 |

> 技术基线为 JavaEE8（`javax.*`），**不使用** `jakarta.*`、Tomcat 10+ 或 Spring Boot 3；选型依据与放弃方案见 [docs/设计/架构设计说明书.md](docs/设计/架构设计说明书.md)。

---

## 三、运行步骤（他机复现）

### 1. 初始化数据库

```bash
# 方式 A：一键建库 + 建表 + 演示数据
mysql -h 127.0.0.1 -u root -p --default-character-set=utf8mb4 < db/init_all.sql

# 方式 B：分步执行
mysql -h 127.0.0.1 -u root -p < db/schema.sql
mysql -h 127.0.0.1 -u root -p < db/data.sql
```

### 2. 配置数据库连接（本地，不入库）

复制 `db/db.properties.example` 为 `db/db.properties`，按本机 MySQL 账号密码修改：

```properties
db.url=jdbc:mysql://localhost:3306/class_score_db?useSSL=false&characterEncoding=utf8&serverTimezone=Asia/Shanghai&allowPublicKeyRetrieval=true
db.user=root
db.password=你的本机MySQL密码
```

`db/db.properties` 已加入 `.gitignore`，仓库中**不保存数据库明文密码**；也可通过环境变量 `DB_USER`、`DB_PASSWORD` 覆盖。

### 3. 打包与部署

```bash
mvn clean package -DskipTests
# 将 target/ClassScoreManager.war 复制到 %TOMCAT_HOME%\webapps\
# 启动 Tomcat 9 后访问 http://localhost:8080/ClassScoreManager/
```

Windows 一键启动脚本见 `deploy/start-class-score.bat`（需先修改脚本内的 JDK/Tomcat/MySQL 路径）。

### 4. 测试账号（密码统一 123456）

| 角色 | 账号 | 说明 |
|---|---|---|
| 管理员 | `admin` | 班级、课程、用户管理 |
| 教师 | `teacher1` / `teacher2` / `teacher3` | 成绩录入与统计，仅能操作任教课程 |
| 学生 | `stu230101` / `stu230201` | 我的成绩与个人统计 |

---

## 四、仓库目录说明

```
.
├── README.md                        题目、技术栈、运行步骤、目录说明、AI 声明
├── AI_LOG.md                        AI 协作记录（时间、工具、提示要点、采纳与修改）
├── .gitignore                       排除编译产物、IDE 配置、本地数据库配置与密钥
├── pom.xml                          Maven 依赖与 WAR 打包配置
├── db/
│   ├── init_all.sql                 一键建库 + 建表 + 演示数据
│   ├── schema.sql                   仅建库与建表（DDL）
│   ├── data.sql                     仅初始化数据（DML）
│   └── db.properties.example        数据库连接配置模板
├── docs/
│   ├── 需求/需求规格说明书.md        边界、角色、用例、功能/非功能需求、验收标准
│   ├── 设计/架构设计说明书.md        分层图、模块图、部署图、ADR 决策记录
│   ├── 设计/数据库设计说明书.md      E-R、表结构、约束、索引设计
│   ├── 设计/接口清单.md              Servlet 路由、参数、返回与错误码
│   ├── 测试/测试用例集.md            主流程与异常路径用例
│   ├── 测试/测试报告.md              执行记录、缺陷与回归
│   ├── 部署说明.md                   环境准备与部署步骤
│   └── 安全自查表.md                 SQL 注入、越权、敏感信息自查
├── deploy/                          Windows 一键启动脚本
└── src/                             JavaEE8 工程源码（entity / dao / servlet / filter / util / webapp）
```

---

## 五、AI 工具使用声明（合规 L1/L2）

本课程为 AI 友好型课程。本仓库在开发过程中使用 **WorkBuddy（Claude）** 辅助完成需求文档骨架、架构与数据库文档撰写、接口清单梳理、测试用例设计以及数据库配置安全化改造；前期选题与 MVP 阶段使用过 VS Code AI 插件完成代码补全、SQL 片段与报错解释。

- **L1 自由使用**：代码补全、API 语法查询、报错解释、单元测试骨架，已在本 README 声明。
- **L2 须声明**：需求拆解、架构方案比选、数据库与接口设计草案、核心业务规则讨论，均在 `AI_LOG.md` 逐条记录提示要点、产出摘要、采纳与人工修改情况。
- **未采纳的 AI 建议**：拒绝将 `javax.servlet.*` 升级为 `jakarta.*`、拒绝引入 Spring Boot 3 / MyBatis-Plus 分页插件、拒绝把数据库密码硬编码在 `DBUtil.java` 中。
- **L3 禁止事项**：未整包提交 AI 生成项目；未伪造运行截图、测试数据或提交时序；核心代码本人可完整解释调用链。

全部协作明细见 [AI_LOG.md](AI_LOG.md)。

---

## 六、里程碑标签

| 标签 | 含义 | 状态 |
|---|---|---|
| `v0.1` | 需求冻结（需求规格说明书与用例模型齐备） | 已发布 |
| `v0.2` | 架构评审通过 | 待后续节点 |
| `v0.3` | 中期检查一 | 待后续节点 |
| `v0.5` | 中期检查二 | 待后续节点 |
| `v1.0` | 答辩验收版本 | 待后续节点 |
