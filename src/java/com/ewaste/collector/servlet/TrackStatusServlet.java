package com.ewaste.collector.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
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
 * Servlet handling tracking of pickup requests by givers
 */
@WebServlet("/giver/trackStatus")
public class TrackStatusServlet extends HttpServlet {
    
    /**
     * Handles the HTTP GET method - shows all pickup requests made by a giver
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
        
        int userId = (int) session.getAttribute("userId");
        String statusFilter = request.getParameter("status");
        Connection conn = null;
        
        try {
            conn = DBConnection.getConnection();
            
            // Base SQL query
            String sql = "SELECT pr.request_id, pr.pickup_address, pr.pickup_date, pr.e_waste_type, " +
                         "pr.latitude, pr.longitude, pr.status, u.name as recycler_name, u.phone_no as recycler_phone " +
                         "FROM pickup_request pr " +
                         "JOIN user u ON pr.recycler_id = u.user_id " +
                         "WHERE pr.user_id = ? ";
            
            // Add status filter if provided
            if (statusFilter != null && !statusFilter.isEmpty() && !statusFilter.equals("ALL")) {
                sql += "AND pr.status = ? ";
            }
            
            // Add order by to sort results
            sql += "ORDER BY pr.pickup_date DESC";
            
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setInt(1, userId);
            
            if (statusFilter != null && !statusFilter.isEmpty() && !statusFilter.equals("ALL")) {
                stmt.setString(2, statusFilter);
            }
            
            ResultSet rs = stmt.executeQuery();
            
            List<Map<String, Object>> requests = new ArrayList<>();
            while (rs.next()) {
                Map<String, Object> requestMap = new HashMap<>();
                requestMap.put("requestId", rs.getInt("request_id"));
                requestMap.put("pickupAddress", rs.getString("pickup_address"));
                requestMap.put("pickupDate", rs.getTimestamp("pickup_date"));
                requestMap.put("eWasteType", rs.getString("e_waste_type"));
                // Handle coordinates for map display with proper null checking
                Double latitude = null;
                Double longitude = null;
                boolean hasValidCoordinates = false;
                
                try {
                    latitude = rs.getObject("latitude") != null ? rs.getDouble("latitude") : null;
                    longitude = rs.getObject("longitude") != null ? rs.getDouble("longitude") : null;
                    
                    // If coordinates are somehow invalid (e.g., 0.0, 0.0), set them to null
                    if (latitude != null && longitude != null) {
                        if (latitude == 0.0 && longitude == 0.0) {
                            System.out.println("TrackStatusServlet: Invalid zero coordinates found for request #" + rs.getInt("request_id") + ", setting to null");
                            latitude = null;
                            longitude = null;
                        } else {
                            hasValidCoordinates = true;
                            System.out.println("TrackStatusServlet: Valid coordinates for request #" + rs.getInt("request_id") + ": " + latitude + ", " + longitude);
                        }
                    }
                } catch (Exception e) {
                    System.err.println("TrackStatusServlet ERROR processing coordinates: " + e.getMessage());
                    e.printStackTrace();
                }
                
                requestMap.put("latitude", latitude);
                requestMap.put("longitude", longitude);
                
                // Add coordinate validity flag for map functionality
                requestMap.put("hasValidCoordinates", hasValidCoordinates);
                requestMap.put("status", rs.getString("status"));
                requestMap.put("recyclerName", rs.getString("recycler_name"));
                requestMap.put("recyclerPhone", rs.getString("recycler_phone"));
                requests.add(requestMap);
            }
            
            request.setAttribute("requests", requests);
            request.setAttribute("statusFilter", statusFilter != null ? statusFilter : "ALL");
            request.getRequestDispatcher("/giver/trackStatus.jsp").forward(request, response);
            
        } catch (SQLException e) {
            request.setAttribute("error", "Database error: " + e.getMessage());
            request.getRequestDispatcher("/common/error.jsp").forward(request, response);
        } finally {
            DBConnection.closeConnection(conn);
        }
    }
}
