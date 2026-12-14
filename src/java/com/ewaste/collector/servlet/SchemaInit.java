package com.ewaste.collector.servlet;

import java.sql.Connection;
import java.sql.SQLException;
import java.sql.Statement;

/**
 * Creates the database tables on first start if they do not exist yet
 * (CREATE TABLE IF NOT EXISTS, so existing data is never touched).
 */
final class SchemaInit {
    private static boolean done = false;

    private static final String[] STATEMENTS = {
        "CREATE TABLE IF NOT EXISTS `user` ( `user_id` int NOT NULL AUTO_INCREMENT, `name` varchar(100) NOT NULL, `email` varchar(100) NOT NULL, `password` varchar(255) NOT NULL, `phone_no` varchar(15) NOT NULL, `address` text NOT NULL, `role` enum('GIVER','RECYCLER') NOT NULL, PRIMARY KEY (`user_id`), UNIQUE KEY `email` (`email`) ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci",
        "CREATE TABLE IF NOT EXISTS `recycler` ( `recycler_id` int NOT NULL, `service_area` text NOT NULL, PRIMARY KEY (`recycler_id`), CONSTRAINT `recycler_ibfk_1` FOREIGN KEY (`recycler_id`) REFERENCES `user` (`user_id`) ON DELETE CASCADE ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci",
        "CREATE TABLE IF NOT EXISTS `notification` ( `notification_id` int NOT NULL AUTO_INCREMENT, `user_id` int NOT NULL, `message` text NOT NULL, `status` enum('UNREAD','READ') DEFAULT 'UNREAD', `timestamp` datetime DEFAULT CURRENT_TIMESTAMP, PRIMARY KEY (`notification_id`), KEY `user_id` (`user_id`), CONSTRAINT `notification_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`) ON DELETE CASCADE ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci",
        "CREATE TABLE IF NOT EXISTS `pickup_request` ( `request_id` int NOT NULL AUTO_INCREMENT, `user_id` int NOT NULL, `recycler_id` int DEFAULT NULL, `pickup_address` text NOT NULL, `pickup_date` datetime NOT NULL, `e_waste_type` varchar(100) NOT NULL, `latitude` double DEFAULT NULL, `longitude` double DEFAULT NULL, `status` enum('PENDING','ASSIGNED','REJECTED','COMPLETED') DEFAULT 'PENDING', PRIMARY KEY (`request_id`), KEY `user_id` (`user_id`), KEY `recycler_id` (`recycler_id`), CONSTRAINT `pickup_request_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`) ON DELETE CASCADE, CONSTRAINT `pickup_request_ibfk_2` FOREIGN KEY (`recycler_id`) REFERENCES `user` (`user_id`) ON DELETE SET NULL ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci"
    };

    private SchemaInit() {}

    static synchronized void ensure(Connection c) {
        if (done) return;
        try (Statement st = c.createStatement()) {
            for (String sql : STATEMENTS) {
                st.execute(sql);
            }
            done = true;
        } catch (SQLException e) {
            System.err.println("SchemaInit: could not create tables: " + e.getMessage());
        }
    }
}
