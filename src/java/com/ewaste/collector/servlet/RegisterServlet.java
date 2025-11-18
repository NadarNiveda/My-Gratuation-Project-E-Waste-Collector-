package com.ewaste.collector.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import jakarta.xml.bind.DatatypeConverter;

/**
 * Servlet handling user registration
 */
@WebServlet("/register")
public class RegisterServlet extends HttpServlet {
    
    /**
     * Handles the HTTP GET method - shows registration form
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("register.jsp").forward(request, response);
    }
    
    /**
     * Handles the HTTP POST method - processes registration form
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");
        String phone = request.getParameter("phone");
        String address = request.getParameter("address");
        String role = request.getParameter("role");
        String serviceArea = request.getParameter("serviceArea");
        
        Connection conn = null;
        
        try {
            // Validate form data
            if (name == null || name.trim().isEmpty() || 
                email == null || email.trim().isEmpty() || 
                password == null || password.trim().isEmpty() ||
                confirmPassword == null || confirmPassword.trim().isEmpty() ||
                phone == null || phone.trim().isEmpty() ||
                address == null || address.trim().isEmpty() ||
                role == null || role.trim().isEmpty()) {
                
                request.setAttribute("error", "All fields are required");
                request.getRequestDispatcher("register.jsp").forward(request, response);
                return;
            }
            
            // Check if passwords match
            if (!password.equals(confirmPassword)) {
                request.setAttribute("error", "Passwords do not match");
                request.getRequestDispatcher("register.jsp").forward(request, response);
                return;
            }
            
            // Validate role
            if (!role.equals("GIVER") && !role.equals("RECYCLER")) {
                request.setAttribute("error", "Invalid role selected");
                request.getRequestDispatcher("register.jsp").forward(request, response);
                return;
            }
            
            // For recyclers, service area is required
            if (role.equals("RECYCLER") && (serviceArea == null || serviceArea.trim().isEmpty())) {
                request.setAttribute("error", "Service area is required for recyclers");
                request.getRequestDispatcher("register.jsp").forward(request, response);
                return;
            }
            
            // Hash the password
            String hashedPassword = hashPassword(password);
            
            // Connect to database
            conn = DBConnection.getConnection();
            
            // Check if email already exists
            PreparedStatement checkStmt = conn.prepareStatement("SELECT user_id FROM user WHERE email = ?");
            checkStmt.setString(1, email);
            ResultSet rs = checkStmt.executeQuery();
            
            if (rs.next()) {
                request.setAttribute("error", "Email already registered");
                request.getRequestDispatcher("register.jsp").forward(request, response);
                return;
            }
            
            // Begin transaction
            conn.setAutoCommit(false);
            
            // Insert user
            String insertUserSql = "INSERT INTO user (name, email, password, phone_no, address, role) VALUES (?, ?, ?, ?, ?, ?)";
            PreparedStatement insertUserStmt = conn.prepareStatement(insertUserSql, Statement.RETURN_GENERATED_KEYS);
            insertUserStmt.setString(1, name);
            insertUserStmt.setString(2, email);
            insertUserStmt.setString(3, hashedPassword);
            insertUserStmt.setString(4, phone);
            insertUserStmt.setString(5, address);
            insertUserStmt.setString(6, role);
            
            int userResult = insertUserStmt.executeUpdate();
            
            if (userResult <= 0) {
                conn.rollback();
                request.setAttribute("error", "Failed to create user");
                request.getRequestDispatcher("register.jsp").forward(request, response);
                return;
            }
            
            // Get the generated user ID
            ResultSet generatedKeys = insertUserStmt.getGeneratedKeys();
            int userId = -1;
            if (generatedKeys.next()) {
                userId = generatedKeys.getInt(1);
            } else {
                conn.rollback();
                request.setAttribute("error", "Failed to get user ID");
                request.getRequestDispatcher("register.jsp").forward(request, response);
                return;
            }
            
            // If recycler, insert into recycler table
            if (role.equals("RECYCLER")) {
                String insertRecyclerSql = "INSERT INTO recycler (recycler_id, service_area) VALUES (?, ?)";
                PreparedStatement insertRecyclerStmt = conn.prepareStatement(insertRecyclerSql);
                insertRecyclerStmt.setInt(1, userId);
                insertRecyclerStmt.setString(2, serviceArea);
                
                int recyclerResult = insertRecyclerStmt.executeUpdate();
                
                if (recyclerResult <= 0) {
                    conn.rollback();
                    request.setAttribute("error", "Failed to create recycler profile");
                    request.getRequestDispatcher("register.jsp").forward(request, response);
                    return;
                }
            }
            
            // Add welcome notification
            String notificationSql = "INSERT INTO notification (user_id, message) VALUES (?, ?)";
            PreparedStatement notificationStmt = conn.prepareStatement(notificationSql);
            notificationStmt.setInt(1, userId);
            notificationStmt.setString(2, "Welcome to E-Waste Collector! Your account has been created successfully.");
            notificationStmt.executeUpdate();
            
            // Commit transaction
            conn.commit();
            
            // Registration successful, redirect to login
            request.setAttribute("success", "Registration successful. Please login.");
            request.getRequestDispatcher("login.jsp").forward(request, response);
            
        } catch (SQLException e) {
            // Rollback transaction if error occurs
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
            
            request.setAttribute("error", "Database error: " + e.getMessage());
            request.getRequestDispatcher("register.jsp").forward(request, response);
        } catch (NoSuchAlgorithmException e) {
            request.setAttribute("error", "Authentication error: " + e.getMessage());
            request.getRequestDispatcher("register.jsp").forward(request, response);
        } finally {
            // Reset auto-commit to true and close connection
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    DBConnection.closeConnection(conn);
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
    }
    
    /**
     * Hash password using SHA-256
     */
    private String hashPassword(String password) throws NoSuchAlgorithmException {
        MessageDigest md = MessageDigest.getInstance("SHA-256");
        byte[] digest = md.digest(password.getBytes());
        return DatatypeConverter.printHexBinary(digest).toLowerCase();
    }
}
