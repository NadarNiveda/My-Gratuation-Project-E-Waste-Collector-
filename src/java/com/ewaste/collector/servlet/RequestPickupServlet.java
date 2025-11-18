package com.ewaste.collector.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/**
 * Servlet handling pickup requests from givers
 */
@WebServlet("/giver/requestPickup")
public class RequestPickupServlet extends HttpServlet {
    
    /**
     * Handles the HTTP GET method - shows pickup request form with recyclers list
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        
        // Check if user is logged in and is a giver
        if (session == null || session.getAttribute("userId") == null || 
            !"GIVER".equals(session.getAttribute("role"))) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        Connection conn = null;
        
        try {
            conn = DBConnection.getConnection();
            
            // Get list of all recyclers
            String recyclerSql = "SELECT u.user_id, u.name, r.service_area FROM user u " +
                                "JOIN recycler r ON u.user_id = r.recycler_id " +
                                "WHERE u.role = 'RECYCLER'";
            PreparedStatement recyclerStmt = conn.prepareStatement(recyclerSql);
            ResultSet recyclerRs = recyclerStmt.executeQuery();
            
            List<Map<String, String>> recyclers = new ArrayList<>();
            while (recyclerRs.next()) {
                Map<String, String> recycler = new HashMap<>();
                recycler.put("id", String.valueOf(recyclerRs.getInt("user_id")));
                recycler.put("name", recyclerRs.getString("name"));
                recycler.put("serviceArea", recyclerRs.getString("service_area"));
                recyclers.add(recycler);
            }
            
            request.setAttribute("recyclers", recyclers);
            request.getRequestDispatcher("/giver/requestPickup.jsp").forward(request, response);
            
        } catch (SQLException e) {
            request.setAttribute("error", "Database error: " + e.getMessage());
            request.getRequestDispatcher("/common/error.jsp").forward(request, response);
        } finally {
            DBConnection.closeConnection(conn);
        }
    }
    
    /**
     * Handles the HTTP POST method - processes pickup request form
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        
        // Check if user is logged in and is a giver
        if (session == null || session.getAttribute("userId") == null || 
            !"GIVER".equals(session.getAttribute("role"))) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        int userId = (int) session.getAttribute("userId");
        String pickupAddress = request.getParameter("pickupAddress");
        String pickupDateStr = request.getParameter("pickupDate");
        String eWasteType = request.getParameter("eWasteType");
        String latitudeStr = request.getParameter("latitude");
        String longitudeStr = request.getParameter("longitude");
        String recyclerIdStr = request.getParameter("recyclerId");
        
        Connection conn = null;
        
        try {
            // Validate mandatory fields
            if (pickupAddress == null || pickupAddress.trim().isEmpty() ||
                pickupDateStr == null || pickupDateStr.trim().isEmpty() ||
                eWasteType == null || eWasteType.trim().isEmpty() ||
                recyclerIdStr == null || recyclerIdStr.trim().isEmpty()) {
                
                request.setAttribute("error", "All fields are required");
                doGet(request, response);
                return;
            }
            
            // Parse date
            SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd'T'HH:mm");
            Date pickupDate;
            try {
                pickupDate = dateFormat.parse(pickupDateStr);
            } catch (ParseException e) {
                request.setAttribute("error", "Invalid date format");
                doGet(request, response);
                return;
            }
            
            // Validate latitude and longitude
            Double latitude = null;
            Double longitude = null;
            
            if (latitudeStr != null && !latitudeStr.trim().isEmpty() &&
                longitudeStr != null && !longitudeStr.trim().isEmpty()) {
                try {
                    latitude = Double.parseDouble(latitudeStr);
                    longitude = Double.parseDouble(longitudeStr);
                    
                    // Validate coordinate ranges
                    if (latitude < -90 || latitude > 90 || longitude < -180 || longitude > 180) {
                        request.setAttribute("error", "Coordinates out of valid range");
                        doGet(request, response);
                        return;
                    }
                } catch (NumberFormatException e) {
                    request.setAttribute("error", "Invalid coordinates");
                    doGet(request, response);
                    return;
                }
            } else {
                // If coordinates are not provided, try to geocode the address
                // This maintains backward compatibility with the old form
                // But the UI now handles this client-side with the "Show on Map" button
                System.out.println("No coordinates provided, would need to geocode the address on server side");
                // We don't actually do server-side geocoding in this implementation
            }
            
            int recyclerId = Integer.parseInt(recyclerIdStr);
            
            // Connect to database
            conn = DBConnection.getConnection();
            
            // Insert pickup request
            String sql = "INSERT INTO pickup_request (user_id, recycler_id, pickup_address, pickup_date, e_waste_type, latitude, longitude, status) " +
                        "VALUES (?, ?, ?, ?, ?, ?, ?, 'PENDING')";
            PreparedStatement stmt = conn.prepareStatement(sql);
            
            stmt.setInt(1, userId);
            stmt.setInt(2, recyclerId);
            stmt.setString(3, pickupAddress);
            stmt.setTimestamp(4, new java.sql.Timestamp(pickupDate.getTime()));
            stmt.setString(5, eWasteType);
            
            if (latitude != null && longitude != null) {
                stmt.setDouble(6, latitude);
                stmt.setDouble(7, longitude);
            } else {
                stmt.setNull(6, java.sql.Types.DOUBLE);
                stmt.setNull(7, java.sql.Types.DOUBLE);
            }
            
            int result = stmt.executeUpdate();
            
            if (result > 0) {
                // Notify giver about the request
                insertNotification(conn, userId, "Your pickup request has been created successfully.");
                
                // Notify recycler about the new request
                insertNotification(conn, recyclerId, "You have a new pickup request from " + session.getAttribute("name"));
                
                // Redirect to dashboard with success message
                request.setAttribute("success", "Pickup request submitted successfully");
                response.sendRedirect(request.getContextPath() + "/giver/dashboard.jsp?success=Pickup request submitted successfully");
            } else {
                request.setAttribute("error", "Failed to submit pickup request");
                doGet(request, response);
            }
            
        } catch (SQLException e) {
            request.setAttribute("error", "Database error: " + e.getMessage());
            request.getRequestDispatcher("/common/error.jsp").forward(request, response);
        } catch (NumberFormatException e) {
            request.setAttribute("error", "Invalid input: " + e.getMessage());
            doGet(request, response);
        } finally {
            DBConnection.closeConnection(conn);
        }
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
