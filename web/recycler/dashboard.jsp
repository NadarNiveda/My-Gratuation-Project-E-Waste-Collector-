<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.Connection, java.sql.PreparedStatement, java.sql.ResultSet, java.sql.SQLException"%>
<%@page import="com.ewaste.collector.servlet.DBConnection"%>
<%
    // Check if user is logged in and is a RECYCLER
    HttpSession userSession = request.getSession(false);
    if (userSession == null || userSession.getAttribute("userId") == null || 
        !"RECYCLER".equals(userSession.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    
    int recyclerId = (int) userSession.getAttribute("userId");
    String recyclerName = (String) userSession.getAttribute("name");
    
    // Get stats and recent activity from database
    Connection conn = null;
    int totalRequests = 0;
    int pendingRequests = 0;
    int completedRequests = 0;
    ResultSet recentRequests = null;
    String serviceArea = "";
    
    try {
        conn = DBConnection.getConnection();
        
        // Get recycler service area
        PreparedStatement areaStmt = conn.prepareStatement(
            "SELECT service_area FROM recycler WHERE recycler_id = ?"
        );
        areaStmt.setInt(1, recyclerId);
        ResultSet areaRs = areaStmt.executeQuery();
        
        if (areaRs.next()) {
            serviceArea = areaRs.getString("service_area");
        }
        
        // Get stats
        PreparedStatement statsStmt = conn.prepareStatement(
            "SELECT COUNT(*) as total, " +
            "SUM(CASE WHEN status = 'PENDING' OR status = 'ASSIGNED' THEN 1 ELSE 0 END) as pending, " +
            "SUM(CASE WHEN status = 'COMPLETED' THEN 1 ELSE 0 END) as completed " +
            "FROM pickup_request WHERE recycler_id = ?"
        );
        statsStmt.setInt(1, recyclerId);
        ResultSet statsRs = statsStmt.executeQuery();
        
        if (statsRs.next()) {
            totalRequests = statsRs.getInt("total");
            pendingRequests = statsRs.getInt("pending");
            completedRequests = statsRs.getInt("completed");
        }
        
        // Get recent pickup requests
        PreparedStatement recentStmt = conn.prepareStatement(
            "SELECT pr.*, u.name as giver_name, u.phone_no as giver_phone " +
            "FROM pickup_request pr " +
            "JOIN user u ON pr.user_id = u.user_id " +
            "WHERE pr.recycler_id = ? " +
            "ORDER BY pr.pickup_date ASC LIMIT 5"
        );
        recentStmt.setInt(1, recyclerId);
        recentRequests = recentStmt.executeQuery();
        
    } catch (SQLException e) {
        e.printStackTrace();
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Recycler Dashboard - E-Waste Collector</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    <link rel="stylesheet" href="../css/style.css">
</head>
<body class="bg-light">
    <!-- Include Header -->
    <jsp:include page="../common/header.jsp" />
    
    <div class="container py-4">
        <!-- Success Message -->
        <% if (request.getParameter("success") != null) { %>
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                <%= request.getParameter("success") %>
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        <% } %>
    
        <!-- Dashboard Header -->
        <div class="row align-items-center mb-4">
            <div class="col-md-8">
                <h2 class="mb-1">Welcome, <%= recyclerName %></h2>
                <p class="text-muted">
                    <i class="bi bi-geo-alt"></i> Service Area: <%= serviceArea %>
                </p>
            </div>
            <div class="col-md-4 text-md-end">
                <a href="viewRequests" class="btn btn-success">
                    <i class="bi bi-truck"></i> View Pickup Requests
                </a>
            </div>
        </div>
        
        <!-- Stats Cards -->
        <div class="row mb-4">
            <div class="col-md-4 mb-3 mb-md-0">
                <div class="card border-0 shadow-sm h-100">
                    <div class="card-body d-flex align-items-center">
                        <div class="rounded bg-primary-subtle p-3 me-3">
                            <i class="bi bi-truck text-primary fs-4"></i>
                        </div>
                        <div>
                            <h6 class="card-subtitle text-muted mb-1">Total Requests</h6>
                            <h2 class="card-title mb-0"><%= totalRequests %></h2>
                        </div>
                    </div>
                </div>
            </div>
            <div class="col-md-4 mb-3 mb-md-0">
                <div class="card border-0 shadow-sm h-100">
                    <div class="card-body d-flex align-items-center">
                        <div class="rounded bg-warning-subtle p-3 me-3">
                            <i class="bi bi-hourglass-split text-warning fs-4"></i>
                        </div>
                        <div>
                            <h6 class="card-subtitle text-muted mb-1">Pending Requests</h6>
                            <h2 class="card-title mb-0"><%= pendingRequests %></h2>
                        </div>
                    </div>
                </div>
            </div>
            <div class="col-md-4">
                <div class="card border-0 shadow-sm h-100">
                    <div class="card-body d-flex align-items-center">
                        <div class="rounded bg-success-subtle p-3 me-3">
                            <i class="bi bi-check-circle text-success fs-4"></i>
                        </div>
                        <div>
                            <h6 class="card-subtitle text-muted mb-1">Completed Pickups</h6>
                            <h2 class="card-title mb-0"><%= completedRequests %></h2>
                        </div>
                    </div>
                </div>
            </div>
        </div>
        
        <!-- Recent Activity and Quick Links -->
        <div class="row">
            <!-- Recent Activity -->
            <div class="col-lg-8 mb-4 mb-lg-0">
                <div class="card border-0 shadow-sm">
                    <div class="card-header bg-white d-flex justify-content-between align-items-center">
                        <h5 class="mb-0">Recent Pickup Requests</h5>
                        <a href="viewRequests" class="btn btn-sm btn-outline-primary">View All</a>
                    </div>
                    <div class="card-body p-0">
                        <div class="table-responsive">
                            <table class="table table-hover mb-0">
                                <thead class="table-light">
                                    <tr>
                                        <th>Giver</th>
                                        <th>E-Waste Type</th>
                                        <th>Pickup Date</th>
                                        <th>Status</th>
                                        <th>Action</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% 
                                    boolean hasRequests = false;
                                    if (recentRequests != null) {
                                        while (recentRequests.next()) { 
                                            hasRequests = true;
                                            int requestId = recentRequests.getInt("request_id");
                                    %>
                                        <tr>
                                            <td><%= recentRequests.getString("giver_name") %></td>
                                            <td><%= recentRequests.getString("e_waste_type") %></td>
                                            <td><%= recentRequests.getTimestamp("pickup_date") %></td>
                                            <td>
                                                <% 
                                                String status = recentRequests.getString("status");
                                                String badgeClass = "";
                                                
                                                if (status.equals("PENDING")) {
                                                    badgeClass = "bg-warning";
                                                } else if (status.equals("ASSIGNED")) {
                                                    badgeClass = "bg-info";
                                                } else if (status.equals("COMPLETED")) {
                                                    badgeClass = "bg-success";
                                                } else if (status.equals("REJECTED")) {
                                                    badgeClass = "bg-danger";
                                                }
                                                %>
                                                <span class="badge <%= badgeClass %>"><%= status %></span>
                                            </td>
                                            <td>
                                                <a href="updateStatus?requestId=<%= requestId %>" class="btn btn-sm btn-outline-primary">
                                                    Update
                                                </a>
                                            </td>
                                        </tr>
                                    <% 
                                        }
                                    }
                                    if (!hasRequests) { 
                                    %>
                                        <tr>
                                            <td colspan="5" class="text-center py-4">
                                                <p class="mb-0 text-muted">No pickup requests assigned to you yet.</p>
                                            </td>
                                        </tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>
            
            <!-- Quick Links and Tips -->
            <div class="col-lg-4">
                <div class="card border-0 shadow-sm mb-4">
                    <div class="card-header bg-white">
                        <h5 class="mb-0">Quick Actions</h5>
                    </div>
                    <div class="card-body">
                        <div class="d-grid gap-2">
                            <a href="viewRequests" class="btn btn-outline-primary">
                                <i class="bi bi-list-ul me-2"></i> View All Requests
                            </a>
                            <a href="viewRequests?status=PENDING" class="btn btn-outline-warning">
                                <i class="bi bi-hourglass-split me-2"></i> Pending Requests
                            </a>
                        </div>
                    </div>
                </div>
                
                <!-- Recycling Tips -->
                <div class="card border-0 shadow-sm">
                    <div class="card-header bg-white">
                        <h5 class="mb-0">Recycling Best Practices</h5>
                    </div>
                    <div class="card-body">
                        <ul class="list-unstyled mb-0">
                            <li class="mb-2 d-flex">
                                <i class="bi bi-check-circle-fill text-success me-2 mt-1"></i>
                                <span>Ensure proper data destruction for all devices with storage.</span>
                            </li>
                            <li class="mb-2 d-flex">
                                <i class="bi bi-check-circle-fill text-success me-2 mt-1"></i>
                                <span>Handle battery-containing devices according to safety protocols.</span>
                            </li>
                            <li class="d-flex">
                                <i class="bi bi-check-circle-fill text-success me-2 mt-1"></i>
                                <span>Provide receipts to givers for their records.</span>
                            </li>
                        </ul>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <!-- Include Footer -->
    <jsp:include page="../common/footer.jsp" />
    
    <!-- Close database connections -->
    <% if (conn != null) {
        try {
            conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    } %>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script src="../js/main.js"></script>
</body>
</html>
