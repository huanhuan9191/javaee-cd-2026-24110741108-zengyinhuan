package com.score.util;

import java.io.File;
import java.io.FileInputStream;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.Properties;

/**
 * 数据库连接工具类
 * 连接参数按以下优先级获取（源码与仓库中均不保存明文口令）：
 * 1) 环境变量 DB_URL / DB_USER / DB_PASSWORD
 * 2) 系统属性 db.config 指向的 db.properties 文件
 * 3) $CATALINA_HOME/conf/db.properties
 * 4) classpath 下的 db.properties（本地复制自 db/db.properties.example）
 */
public class DBUtil {

    private static final String DRIVER = "com.mysql.cj.jdbc.Driver";
    private static final String DEFAULT_URL =
            "jdbc:mysql://localhost:3306/class_score_db"
            + "?useSSL=false&characterEncoding=utf8&serverTimezone=Asia/Shanghai&allowPublicKeyRetrieval=true";

    private static final String URL;
    private static final String USER;
    private static final String PWD;

    static {
        try {
            Class.forName(DRIVER);
        } catch (ClassNotFoundException e) {
            throw new ExceptionInInitializerError("MySQL 驱动加载失败：" + e.getMessage());
        }

        Properties props = new Properties();
        loadProperties(props);
        URL = firstNonBlank(System.getenv("DB_URL"), props.getProperty("db.url"), DEFAULT_URL);
        USER = firstNonBlank(System.getenv("DB_USER"), props.getProperty("db.user"), "root");
        PWD = firstNonBlank(System.getenv("DB_PASSWORD"), props.getProperty("db.password"), "");
    }

    private static void loadProperties(Properties props) {
        String configPath = System.getProperty("db.config");
        if (configPath != null && !configPath.trim().isEmpty()) {
            try (InputStream in = new FileInputStream(new File(configPath.trim()))) {
                props.load(in);
                return;
            } catch (Exception e) {
                System.err.println("[DBUtil] 读取 db.config 失败：" + e.getMessage());
            }
        }
        String catalina = System.getenv("CATALINA_HOME");
        if (catalina != null && !catalina.trim().isEmpty()) {
            File conf = new File(catalina.trim(), "conf/db.properties");
            if (conf.isFile()) {
                try (InputStream in = new FileInputStream(conf)) {
                    props.load(in);
                    return;
                } catch (Exception e) {
                    System.err.println("[DBUtil] 读取 conf/db.properties 失败：" + e.getMessage());
                }
            }
        }
        try (InputStream in = DBUtil.class.getClassLoader().getResourceAsStream("db.properties")) {
            if (in != null) {
                props.load(in);
            }
        } catch (Exception e) {
            System.err.println("[DBUtil] 读取 classpath/db.properties 失败：" + e.getMessage());
        }
    }

    private static String firstNonBlank(String... candidates) {
        for (String c : candidates) {
            if (c != null && !c.trim().isEmpty()) {
                return c.trim();
            }
        }
        return "";
    }

    public static Connection getConn() {
        try {
            return DriverManager.getConnection(URL, USER, PWD);
        } catch (SQLException e) {
            throw new RuntimeException("数据库连接失败，请检查 MySQL 是否启动及 db.properties 配置：" + e.getMessage(), e);
        }
    }

    public static void close(Connection conn, PreparedStatement ps, ResultSet rs) {
        try {
            if (rs != null) rs.close();
        } catch (SQLException ignored) {
        }
        try {
            if (ps != null) ps.close();
        } catch (SQLException ignored) {
        }
        try {
            if (conn != null) conn.close();
        } catch (SQLException ignored) {
        }
    }

    public static void close(Connection conn, PreparedStatement ps) {
        close(conn, ps, null);
    }
}
