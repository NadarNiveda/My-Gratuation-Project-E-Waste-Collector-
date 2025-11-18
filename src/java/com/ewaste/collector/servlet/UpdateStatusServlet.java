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

/**
 * Servlet handling updating pickup request status by recyclers
 */
@WebServlet("/recycler/updateStatus")
public class UpdateStatusServlet extends HttpServlet {
    
    /**
     * Handles the HTTP GET method - shows status update form for a specific request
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
        
        String requestIdStr = request.getParameter("requestId");
        if (requestIdStr == null || requestIdStr.trim().isEmpty()) {
            request.setAttribute("error", "Request ID is required");
            request.getRequestDispatcher("/recycler/viewRequests").forward(request, response);
            return;
        }
        
        int requestId;
        try {
            requestId = Integer.parseInt(requestIdStr);
        } catch (NumberFormatException e) {
            request.setAttribute("error", "Invalid request ID");
            request.getRequestDispatcher("/recycler/viewRequests").forward(request, response);
            return;
        }
        
        int recyclerId = (int) session.getAttribute("userId");
        Connection conn = null;
        
        try {
            conn = DBConnection.getConnection();
            System.out.println("UpdateStatusServlet: Database connection established");
            
            // Get request details
            String sql = "SELECT pr.*, u.name as giver_name, u.phone_no as giver_phone " +
                         "FROM pickup_request pr " +
                         "JOIN user u ON pr.user_id = u.user_id " +
                         "WHERE pr.request_id = ? AND pr.recycler_id = ?";
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setInt(1, requestId);
            stmt.setInt(2, recyclerId);
            
            System.out.println("UpdateStatusServlet: Executing query for request ID " + requestId + " and recycler ID " + recyclerId);
            ResultSet rs = stmt.executeQuery();
            System.out.println("UpdateStatusServlet: Query executed successfully");
            
            if (rs.next()) {
                try {
                    request.setAttribute("requestId", rs.getInt("request_id"));
                    request.setAttribute("pickupAddress", rs.getString("pickup_address"));
                    request.setAttribute("pickupDate", rs.getTimestamp("pickup_date"));
                    request.setAttribute("eWasteType", rs.getString("e_waste_type"));
                    
                    // Handle coordinates for map display with proper null checking
                    Double latitude = null;
                    Double longitude = null;
                    boolean hasValidCoordinates = false;
                    
                    try {
                        // Raw values from database for detailed debugging
                        Object latObj = rs.getObject("latitude");
                        Object lngObj = rs.getObject("longitude");
                        
                        System.out.println("UpdateStatusServlet DEBUG: Raw latitude object: " + 
                                          (latObj != null ? latObj.toString() + " (class: " + latObj.getClass().getName() + ")" : "null"));
                        System.out.println("UpdateStatusServlet DEBUG: Raw longitude object: " + 
                                          (lngObj != null ? lngObj.toString() + " (class: " + lngObj.getClass().getName() + ")" : "null"));
                        
                        // Process into Double objects with null safety
                        latitude = latObj != null ? rs.getDouble("latitude") : null;
                        longitude = lngObj != null ? rs.getDouble("longitude") : null;
                        
                        System.out.println("UpdateStatusServlet DEBUG: Parsed latitude: " + latitude);
                        System.out.println("UpdateStatusServlet DEBUG: Parsed longitude: " + longitude);
                        
                        // Validate coordinates (check for null, 0.0, NaN, or extreme values)
                        if (latitude != null && longitude != null) {
                            if (latitude == 0.0 && longitude == 0.0) {
                                System.out.println("UpdateStatusServlet: Invalid zero coordinates found, setting to null");
                                latitude = null;
                                longitude = null;
                            } else if (Double.isNaN(latitude) || Double.isNaN(longitude)) {
                                System.out.println("UpdateStatusServlet: Invalid NaN coordinates found, setting to null");
                                latitude = null;
                                longitude = null;
                            } else if (Math.abs(latitude) > 90 || Math.abs(longitude) > 180) {
                                System.out.println("UpdateStatusServlet: Invalid coordinate range found, setting to null");
                                latitude = null;
                                longitude = null;
                            } else {
                                hasValidCoordinates = true;
                                System.out.println("UpdateStatusServlet: Valid coordinates confirmed: " + latitude + ", " + longitude);
                            }
                        } else {
                            System.out.println("UpdateStatusServlet: At least one coordinate is null");
                        }
                        
                        // Set attributes for JSP
                        request.setAttribute("latitude", latitude);
                        request.setAttribute("longitude", longitude);
                        request.setAttribute("hasValidCoordinates", hasValidCoordinates);
                        
                        System.out.println("UpdateStatusServlet: hasValidCoordinates set to: " + hasValidCoordinates);
                    } catch (Exception e) {
                        System.err.println("UpdateStatusServlet ERROR processing coordinates: " + e.getMessage());
                        e.printStackTrace();
                        // Set defaults if there was an error
                        request.setAttribute("latitude", null);
                        request.setAttribute("longitude", null);
                        request.setAttribute("hasValidCoordinates", false);
                    }
                    
                    request.setAttribute("currentStatus", rs.getString("status"));
                    request.setAttribute("giverName", rs.getString("giver_name"));
                    request.setAttribute("giverPhone", rs.getString("giver_phone"));
                    request.setAttribute("giverId", rs.getInt("user_id"));
                    
                    System.out.println("UpdateStatusServlet: Retrieved request data successfully");
                    System.out.println("UpdateStatusServlet: Coordinates - Lat: " + latitude + ", Long: " + longitude);
                    System.out.println("UpdateStatusServlet: Has valid coordinates: " + hasValidCoordinates);
                    
                    request.getRequestDispatcher("/recycler/updateStatus.jsp").forward(request, response);
                } catch (SQLException e) {
                    System.err.println("UpdateStatusServlet ERROR processing ResultSet: " + e.getMessage());
                    e.printStackTrace();
                    request.setAttribute("error", "Error processing request data: " + e.getMessage());
                    request.getRequestDispatcher("/recycler/viewRequests").forward(request, response);
                }
            } else {
                System.out.println("UpdateStatusServlet: No request found with ID " + requestId + " for recycler " + recyclerId);
                request.setAttribute("error", "Request not found or not assigned to you");
                request.getRequestDispatcher("/recycler/viewRequests").forward(request, response);
            }
            
        } catch (SQLException e) {
            System.err.println("UpdateStatusServlet ERROR: " + e.getMessage());
            e.printStackTrace();
            request.setAttribute("error", "Database error: " + e.getMessage());
            request.getRequestDispatcher("/common/error.jsp").forward(request, response);
        } finally {
            DBConnection.closeConnection(conn);
        }
    }
    
    /**
     * Handles the HTTP POST method - processes status update
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        
        // Check if user is logged in and is a recycler
        if (session == null || session.getAttribute("userId") == null || 
            !"RECYCLER".equals(session.getAttribute("role"))) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        String requestIdStr = request.getParameter("requestId");
        String newStatus = request.getParameter("status");
        String giverIdStr = request.getParameter("giverId");
        
        if (requestIdStr == null || requestIdStr.trim().isEmpty() || 
            newStatus == null || newStatus.trim().isEmpty() ||
            giverIdStr == null || giverIdStr.trim().isEmpty()) {
            request.setAttribute("error", "Request ID and status are required");
            request.getRequestDispatcher("/recycler/viewRequests").forward(request, response);
            return;
        }
        
        int requestId;
        int giverId;
        try {
            requestId = Integer.parseInt(requestIdStr);
            giverId = Integer.parseInt(giverIdStr);
        } catch (NumberFormatException e) {
            request.setAttribute("error", "Invalid request ID or giver ID");
            request.getRequestDispatcher("/recycler/viewRequests").forward(request, response);
            return;
        }
        
        // Validate status value
        if (!newStatus.equals("ASSIGNED") && !newStatus.equals("REJECTED") && !newStatus.equals("COMPLETED")) {
            request.setAttribute("error", "Invalid status");
            request.getRequestDispatcher("/recycler/viewRequests").forward(request, response);
            return;
        }
        
        int recyclerId = (int) session.getAttribute("userId");
        Connection conn = null;
        
        try {
            conn = DBConnection.getConnection();
            System.out.println("UpdateStatusServlet (POST): Database connection established");
            
            // Begin transaction
            conn.setAutoCommit(false);
            System.out.println("UpdateStatusServlet (POST): Transaction started");
            
            // Update request status
            String updateSql = "UPDATE pickup_request SET status = ? WHERE request_id = ? AND recycler_id = ?";
            PreparedStatement updateStmt = conn.prepareStatement(updateSql);
            updateStmt.setString(1, newStatus);
            updateStmt.setInt(2, requestId);
            updateStmt.setInt(3, recyclerId);
            
            System.out.println("UpdateStatusServlet (POST): Executing update for status: " + newStatus + 
                               ", request ID: " + requestId + ", recycler ID: " + recyclerId);
            int updateCount = updateStmt.executeUpdate();
            System.out.println("UpdateStatusServlet (POST): Update affected " + updateCount + " rows");
            
            if (updateCount > 0) {
                // Create notifications for both giver and recycler
                String recyclerName = (String) session.getAttribute("name");
                String giverNotification = "Your pickup request status has been updated to " + newStatus + " by " + recyclerName;
                String recyclerNotification = "You have updated pickup request #" + requestId + " status to " + newStatus;
                
                // Notify giver
                insertNotification(conn, giverId, giverNotification);
                
                // Notify recycler
                insertNotification(conn, recyclerId, recyclerNotification);
                
                // Commit transaction
                conn.commit();
                
                // Redirect with success message
                response.sendRedirect(request.getContextPath() + "/recycler/viewRequests?success=Status updated successfully");
            } else {
                conn.rollback();
                request.setAttribute("error", "Failed to update status or request not found");
                request.getRequestDispatcher("/recycler/viewRequests").forward(request, response);
            }
            
        } catch (SQLException e) {
            // Rollback transaction if error occurs
            System.err.println("UpdateStatusServlet ERROR: " + e.getMessage());
            e.printStackTrace();
            
            if (conn != null) {
                try {
                    conn.rollback();
                    System.out.println("UpdateStatusServlet: Transaction rolled back due to error");
                } catch (SQLException ex) {
                    System.err.println("UpdateStatusServlet ERROR during rollback: " + ex.getMessage());
                    ex.printStackTrace();
                }
            }
            
            request.setAttribute("error", "Database error: " + e.getMessage());
            request.getRequestDispatcher("/common/error.jsp").forward(request, response);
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
     * Insert notification for user
     */
    private void insertNotification(Connection conn, int userId, String message) throws SQLException {
        String sql = "INSERT INTO notification (user_id, message) VALUES (?, ?)";
        PreparedStatement stmt = conn.prepareStatement(sql);
        stmt.setInt(1, userId);
        stmt.setString(2, message);
        stmt.executeUpdate();
    }
}
