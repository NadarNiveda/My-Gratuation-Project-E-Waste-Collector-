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
 * Servlet handling user login
 */
@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    
    /**
     * Handles the HTTP GET method - shows login form
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        
        // If user is already logged in, redirect to appropriate dashboard
        if (session != null && session.getAttribute("userId") != null) {
            String role = (String) session.getAttribute("role");
            if ("GIVER".equals(role)) {
                response.sendRedirect("giver/dashboard.jsp");
            } else if ("RECYCLER".equals(role)) {
                response.sendRedirect("recycler/dashboard.jsp");
            }
            return;
        }
        
        // Otherwise, show login page
        request.getRequestDispatcher("login.jsp").forward(request, response);
    }
    
    /**
     * Handles the HTTP POST method - processes login form
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        Connection conn = null;
        
        try {
            // Validate inputs
            if (email == null || email.trim().isEmpty() || password == null || password.trim().isEmpty()) {
                request.setAttribute("error", "Email and password are required");
                request.getRequestDispatcher("login.jsp").forward(request, response);
                return;
            }
            
            // Hash the password
            String hashedPassword = hashPassword(password);
            
            // Connect to database
            conn = DBConnection.getConnection();
            
            // Query to check user credentials
            String sql = "SELECT user_id, name, role FROM user WHERE email = ? AND password = ?";
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setString(1, email);
            stmt.setString(2, hashedPassword);
            
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                // Login successful
                int userId = rs.getInt("user_id");
                String name = rs.getString("name");
                String role = rs.getString("role");
                
                // Create session
                HttpSession session = request.getSession();
                session.setAttribute("userId", userId);
                session.setAttribute("name", name);
                session.setAttribute("email", email);
                session.setAttribute("role", role);
                
                // Add notification for login
                insertNotification(conn, userId, "You have successfully logged in.");
                
                // Redirect to appropriate dashboard
                if ("GIVER".equals(role)) {
                    response.sendRedirect("giver/dashboard.jsp");
                } else if ("RECYCLER".equals(role)) {
                    response.sendRedirect("recycler/dashboard.jsp");
                }
            } else {
                // Login failed
                request.setAttribute("error", "Invalid email or password");
                request.getRequestDispatcher("login.jsp").forward(request, response);
            }
        } catch (SQLException e) {
            request.setAttribute("error", "Database error: " + e.getMessage());
            request.getRequestDispatcher("common/error.jsp").forward(request, response);
        } catch (NoSuchAlgorithmException e) {
            request.setAttribute("error", "Authentication error: " + e.getMessage());
            request.getRequestDispatcher("common/error.jsp").forward(request, response);
        } finally {
            DBConnection.closeConnection(conn);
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
