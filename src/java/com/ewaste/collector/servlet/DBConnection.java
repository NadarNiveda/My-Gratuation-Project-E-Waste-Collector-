package com.ewaste.collector.servlet;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * DBConnection provides a utility for database connection
 */
public class DBConnection {
    // Database connection parameters.
    // Read from environment variables so no credentials live in source code.
    // Local development defaults: set DB_PASSWORD in your environment.
    private static final String JDBC_URL = env("DB_URL",
            "jdbc:mysql://localhost:3306/project?useSSL=false&allowPublicKeyRetrieval=true");
    private static final String USERNAME = env("DB_USER", "root");
    private static final String PASSWORD = env("DB_PASSWORD", "");

    private static String env(String name, String fallback) {
        String value = System.getenv(name);
        return (value == null || value.isEmpty()) ? fallback : value;
    }

    /**
     * Get database connection
     * @return Connection object for database operations
     * @throws SQLException if connection fails
     */
    public static Connection getConnection() throws SQLException {
        try {
            // Load MySQL JDBC driver
            Class.forName("com.mysql.cj.jdbc.Driver");
            
            // Return connection
            Connection conn = DriverManager.getConnection(JDBC_URL, USERNAME, PASSWORD);
            SchemaInit.ensure(conn);
            return conn;
        } catch (ClassNotFoundException e) {
            throw new SQLException("JDBC Driver not found", e);
        } catch (SQLException e) {
            throw new SQLException("Failed to connect to database", e);
        }
    }
    
    /**
     * Close database connection
     * @param connection The connection to close
     */
    public static void closeConnection(Connection connection) {
        if (connection != null) {
            try {
                connection.close();
            } catch (SQLException e) {
                System.err.println("Error closing database connection: " + e.getMessage());
            }
        }
    }
}
