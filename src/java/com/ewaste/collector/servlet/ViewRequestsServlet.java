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
 * Servlet handling viewing pickup requests for recyclers
 */
@WebServlet("/recycler/viewRequests")
public class ViewRequestsServlet extends HttpServlet {
    
    /**
     * Handles the HTTP GET method - shows all pickup requests assigned to a recycler
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        
        // Check if user is logged in and is a recycler
        if (session == null || session.getAttribute("userId") == null || 
            !"RECYCLER".equals(session.getAttribute("role"))) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        int recyclerId = (int) session.getAttribute("userId");
        String statusFilter = request.getParameter("status");
        Connection conn = null;
        
        try {
            conn = DBConnection.getConnection();
            System.out.println("ViewRequestsServlet: Database connection established");
            
            // Base SQL query
            String sql = "SELECT pr.request_id, pr.pickup_address, pr.pickup_date, pr.e_waste_type, " +
                         "pr.latitude, pr.longitude, pr.status, u.name as giver_name, u.phone_no as giver_phone " +
                         "FROM pickup_request pr " +
                         "JOIN user u ON pr.user_id = u.user_id " +
                         "WHERE pr.recycler_id = ? ";
            
            // Add status filter if provided
            if (statusFilter != null && !statusFilter.isEmpty() && !statusFilter.equals("ALL")) {
                sql += "AND pr.status = ? ";
            }
            
            // Add order by to sort results
            sql += "ORDER BY pr.pickup_date ASC";
            
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setInt(1, recyclerId);
            
            if (statusFilter != null && !statusFilter.isEmpty() && !statusFilter.equals("ALL")) {
                stmt.setString(2, statusFilter);
            }
            
            System.out.println("ViewRequestsServlet: Executing query: " + sql + " with recycler ID: " + recyclerId);
            ResultSet rs = stmt.executeQuery();
            System.out.println("ViewRequestsServlet: Query executed successfully");
            
            List<Map<String, Object>> requests = new ArrayList<>();
            while (rs.next()) {
                Map<String, Object> requestMap = new HashMap<>();
                try {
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
                                System.out.println("ViewRequestsServlet: Invalid zero coordinates found for request #" + rs.getInt("request_id") + ", setting to null");
                                latitude = null;
                                longitude = null;
                            } else {
                                hasValidCoordinates = true;
                                System.out.println("ViewRequestsServlet: Valid coordinates for request #" + rs.getInt("request_id") + ": " + latitude + ", " + longitude);
                            }
                        }
                    } catch (Exception e) {
                        System.err.println("ViewRequestsServlet ERROR processing coordinates: " + e.getMessage());
                        e.printStackTrace();
                    }
                    
                    requestMap.put("latitude", latitude);
                    requestMap.put("longitude", longitude);
                    
                    // Add coordinate validity flag for map functionality
                    requestMap.put("hasValidCoordinates", hasValidCoordinates);
                    requestMap.put("status", rs.getString("status"));
                    requestMap.put("giverName", rs.getString("giver_name"));
                    requestMap.put("giverPhone", rs.getString("giver_phone"));
                    requests.add(requestMap);
                    System.out.println("ViewRequestsServlet: Added request ID: " + rs.getInt("request_id"));
                } catch (SQLException e) {
                    System.out.println("ViewRequestsServlet: Error processing result set row: " + e.getMessage());
                }
            }
            System.out.println("ViewRequestsServlet: Processed " + requests.size() + " requests");
            
            request.setAttribute("requests", requests);
            request.setAttribute("statusFilter", statusFilter != null ? statusFilter : "ALL");
            request.getRequestDispatcher("/recycler/viewRequests.jsp").forward(request, response);
            
        } catch (SQLException e) {
            System.err.println("ViewRequestsServlet ERROR: " + e.getMessage());
            e.printStackTrace();
            request.setAttribute("error", "Database error: " + e.getMessage());
            request.getRequestDispatcher("/common/error.jsp").forward(request, response);
        } finally {
            DBConnection.closeConnection(conn);
        }
    }
}
