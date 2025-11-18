<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.Connection, java.sql.PreparedStatement, java.sql.ResultSet, java.sql.SQLException"%>
<%@page import="com.ewaste.collector.servlet.DBConnection"%>
<%
    // Check if user is logged in and is a GIVER
    HttpSession userSession = request.getSession(false);
    if (userSession == null || userSession.getAttribute("userId") == null || 
        !"GIVER".equals(userSession.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    
    int userId = (int) userSession.getAttribute("userId");
    String userName = (String) userSession.getAttribute("name");
    
    // Get stats and recent activity from database
    Connection conn = null;
    int totalRequests = 0;
    int pendingRequests = 0;
    int completedRequests = 0;
    ResultSet recentPickups = null;
    
    try {
        conn = DBConnection.getConnection();
        
        // Get stats
        PreparedStatement statsStmt = conn.prepareStatement(
            "SELECT COUNT(*) as total, " +
            "SUM(CASE WHEN status = 'PENDING' THEN 1 ELSE 0 END) as pending, " +
            "SUM(CASE WHEN status = 'COMPLETED' THEN 1 ELSE 0 END) as completed " +
            "FROM pickup_request WHERE user_id = ?"
        );
        statsStmt.setInt(1, userId);
        ResultSet statsRs = statsStmt.executeQuery();
        
        if (statsRs.next()) {
            totalRequests = statsRs.getInt("total");
            pendingRequests = statsRs.getInt("pending");
            completedRequests = statsRs.getInt("completed");
        }
        
        // Get recent pickup requests
        PreparedStatement recentStmt = conn.prepareStatement(
            "SELECT pr.*, u.name as recycler_name " +
            "FROM pickup_request pr " +
            "JOIN user u ON pr.recycler_id = u.user_id " +
            "WHERE pr.user_id = ? " +
            "ORDER BY pr.pickup_date DESC LIMIT 5"
        );
        recentStmt.setInt(1, userId);
        recentPickups = recentStmt.executeQuery();
        
    } catch (SQLException e) {
        e.printStackTrace();
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Giver Dashboard - E-Waste Collector</title>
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
            <div class="col-md-6">
                <h2 class="mb-1">Welcome, <%= userName %></h2>
                <p class="text-muted">Here's what's happening with your e-waste pickups</p>
            </div>
            <div class="col-md-6 text-md-end">
                <a href="requestPickup" class="btn btn-success">
                    <i class="bi bi-plus-circle"></i> Request New Pickup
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
                            <h6 class="card-subtitle text-muted mb-1">Total Pickups</h6>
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
                            <h6 class="card-subtitle text-muted mb-1">Pending Pickups</h6>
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
                        <a href="trackStatus" class="btn btn-sm btn-outline-primary">View All</a>
                    </div>
                    <div class="card-body p-0">
                        <div class="table-responsive">
                            <table class="table table-hover mb-0">
                                <thead class="table-light">
                                    <tr>
                                        <th>Recycler</th>
                                        <th>E-Waste Type</th>
                                        <th>Pickup Date</th>
                                        <th>Status</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% 
                                    boolean hasRequests = false;
                                    if (recentPickups != null) {
                                        while (recentPickups.next()) { 
                                            hasRequests = true;
                                    %>
                                        <tr>
                                            <td><%= recentPickups.getString("recycler_name") %></td>
                                            <td><%= recentPickups.getString("e_waste_type") %></td>
                                            <td><%= recentPickups.getTimestamp("pickup_date") %></td>
                                            <td>
                                                <% 
                                                String status = recentPickups.getString("status");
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
                                        </tr>
                                    <% 
                                        }
                                    }
                                    if (!hasRequests) { 
                                    %>
                                        <tr>
                                            <td colspan="4" class="text-center py-4">
                                                <p class="mb-0 text-muted">You haven't made any pickup requests yet.</p>
                                                <a href="requestPickup" class="btn btn-sm btn-success mt-2">Request a Pickup</a>
                                            </td>
                                        </tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>
            
            <!-- Quick Links -->
            <div class="col-lg-4">
                <div class="card border-0 shadow-sm mb-4">
                    <div class="card-header bg-white">
                        <h5 class="mb-0">Quick Actions</h5>
                    </div>
                    <div class="card-body">
                        <div class="d-grid gap-2">
                            <a href="requestPickup" class="btn btn-outline-success">
                                <i class="bi bi-plus-circle me-2"></i> New Pickup Request
                            </a>
                            <a href="trackStatus" class="btn btn-outline-primary">
                                <i class="bi bi-search me-2"></i> Track Pickups
                            </a>
                        </div>
                    </div>
                </div>
                
                <!-- E-Waste Tips -->
                <div class="card border-0 shadow-sm">
                    <div class="card-header bg-white">
                        <h5 class="mb-0">E-Waste Tips</h5>
                    </div>
                    <div class="card-body">
                        <ul class="list-unstyled mb-0">
                            <li class="mb-2 d-flex">
                                <i class="bi bi-info-circle text-primary me-2 mt-1"></i>
                                <span>Back up important data before recycling devices.</span>
                            </li>
                            <li class="mb-2 d-flex">
                                <i class="bi bi-info-circle text-primary me-2 mt-1"></i>
                                <span>Remove batteries from devices when possible.</span>
                            </li>
                            <li class="d-flex">
                                <i class="bi bi-info-circle text-primary me-2 mt-1"></i>
                                <span>Consider donating working electronics instead of recycling.</span>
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
