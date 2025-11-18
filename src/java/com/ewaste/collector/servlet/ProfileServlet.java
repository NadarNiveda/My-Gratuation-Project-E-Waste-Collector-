package com.ewaste.collector.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import jakarta.xml.bind.DatatypeConverter;

/**
 * Servlet handling user profile management
 */
@WebServlet("/profile")
public class ProfileServlet extends HttpServlet {
    
    /**
     * Handles the HTTP GET method - displays profile form
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        
        // Check if user is logged in
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        int userId = (int) session.getAttribute("userId");
        Connection conn = null;
        
        try {
            conn = DBConnection.getConnection();
            
            // Get user data
            String userSql = "SELECT * FROM user WHERE user_id = ?";
            PreparedStatement userStmt = conn.prepareStatement(userSql);
            userStmt.setInt(1, userId);
            ResultSet userRs = userStmt.executeQuery();
            
            if (userRs.next()) {
                request.setAttribute("userName", userRs.getString("name"));
                request.setAttribute("userEmail", userRs.getString("email"));
                request.setAttribute("userPhone", userRs.getString("phone_no"));
                request.setAttribute("userAddress", userRs.getString("address"));
                
                // If user is recycler, get service area
                String role = userRs.getString("role");
                if ("RECYCLER".equals(role)) {
                    String recyclerSql = "SELECT service_area FROM recycler WHERE recycler_id = ?";
                    PreparedStatement recyclerStmt = conn.prepareStatement(recyclerSql);
                    recyclerStmt.setInt(1, userId);
                    ResultSet recyclerRs = recyclerStmt.executeQuery();
                    
                    if (recyclerRs.next()) {
                        request.setAttribute("serviceArea", recyclerRs.getString("service_area"));
                    }
                }
            } else {
                // User not found, redirect to login
                session.invalidate();
                response.sendRedirect(request.getContextPath() + "/login.jsp");
                return;
            }
            
            request.getRequestDispatcher("profile.jsp").forward(request, response);
            
        } catch (SQLException e) {
            request.setAttribute("error", "Database error: " + e.getMessage());
            request.getRequestDispatcher("/common/error.jsp").forward(request, response);
        } finally {
            DBConnection.closeConnection(conn);
        }
    }
    
    /**
     * Handles the HTTP POST method - updates profile
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        
        // Check if user is logged in
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        int userId = (int) session.getAttribute("userId");
        Connection conn = null;
        
        try {
            // Get form data
            String name = request.getParameter("name");
            String phone = request.getParameter("phone");
            String address = request.getParameter("address");
            String serviceArea = request.getParameter("serviceArea");
            String currentPassword = request.getParameter("currentPassword");
            String newPassword = request.getParameter("newPassword");
            String confirmPassword = request.getParameter("confirmPassword");
            
            // Validate form data
            if (name == null || name.trim().isEmpty() || 
                phone == null || phone.trim().isEmpty() || 
                address == null || address.trim().isEmpty()) {
                
                request.setAttribute("error", "Name, phone and address are required");
                doGet(request, response);
                return;
            }
            
            // Connect to database
            conn = DBConnection.getConnection();
            
            // Begin transaction for potential multiple updates
            conn.setAutoCommit(false);
            
            // Update user information
            String updateUserSql = "UPDATE user SET name = ?, phone_no = ?, address = ? WHERE user_id = ?";
            PreparedStatement updateUserStmt = conn.prepareStatement(updateUserSql);
            updateUserStmt.setString(1, name);
            updateUserStmt.setString(2, phone);
            updateUserStmt.setString(3, address);
            updateUserStmt.setInt(4, userId);
            updateUserStmt.executeUpdate();
            
            // Update session name
            session.setAttribute("name", name);
            
            // If user is recycler, update service area
            if ("RECYCLER".equals(session.getAttribute("role")) && serviceArea != null) {
                String updateRecyclerSql = "UPDATE recycler SET service_area = ? WHERE recycler_id = ?";
                PreparedStatement updateRecyclerStmt = conn.prepareStatement(updateRecyclerSql);
                updateRecyclerStmt.setString(1, serviceArea);
                updateRecyclerStmt.setInt(2, userId);
                updateRecyclerStmt.executeUpdate();
            }
            
            // Handle password change if requested
            if (currentPassword != null && !currentPassword.trim().isEmpty() &&
                newPassword != null && !newPassword.trim().isEmpty() &&
                confirmPassword != null && !confirmPassword.trim().isEmpty()) {
                
                // Check if passwords match
                if (!newPassword.equals(confirmPassword)) {
                    // Commit other changes
                    conn.commit();
                    request.setAttribute("error", "New passwords do not match");
                    doGet(request, response);
                    return;
                }
                
                // Verify current password
                String checkPasswordSql = "SELECT password FROM user WHERE user_id = ?";
                PreparedStatement checkPasswordStmt = conn.prepareStatement(checkPasswordSql);
                checkPasswordStmt.setInt(1, userId);
                ResultSet passwordRs = checkPasswordStmt.executeQuery();
                
                if (passwordRs.next()) {
                    String storedPassword = passwordRs.getString("password");
                    String hashedCurrentPassword = hashPassword(currentPassword);
                    
                    if (!storedPassword.equals(hashedCurrentPassword)) {
                        // Commit other changes
                        conn.commit();
                        request.setAttribute("error", "Current password is incorrect");
                        doGet(request, response);
                        return;
                    }
                    
                    // Update password
                    String updatePasswordSql = "UPDATE user SET password = ? WHERE user_id = ?";
                    PreparedStatement updatePasswordStmt = conn.prepareStatement(updatePasswordSql);
                    updatePasswordStmt.setString(1, hashPassword(newPassword));
                    updatePasswordStmt.setInt(2, userId);
                    updatePasswordStmt.executeUpdate();
                }
            }
            
            // Commit all changes
            conn.commit();
            
            // Add notification about profile update
            insertNotification(conn, userId, "Your profile has been updated successfully");
            
            // Redirect with success message
            request.setAttribute("success", "Profile updated successfully");
            doGet(request, response);
            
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
            doGet(request, response);
        } catch (NoSuchAlgorithmException e) {
            request.setAttribute("error", "Authentication error: " + e.getMessage());
            doGet(request, response);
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
    
    /**
     * Insert notification for user
     */
    private void insertNotification(Connection conn, int userId, String message) {
        try {
            String sql = "INSERT INTO notification (user_id, message) VALUES (?, ?)";
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setInt(1, userId);
            stmt.setString(2, message);
            stmt.executeUpdate();
        } catch (SQLException e) {
            System.err.println("Error creating notification: " + e.getMessage());
        }
    }
}