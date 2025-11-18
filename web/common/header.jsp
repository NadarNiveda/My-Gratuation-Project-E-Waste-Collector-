<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // Get current user information from session
    HttpSession userSession = request.getSession(false);
    String role = (String) (userSession != null ? userSession.getAttribute("role") : null);
    String name = (String) (userSession != null ? userSession.getAttribute("name") : null);
    
    // Determine the home page link based on user role
    String homeLink = "";
    if (role != null) {
        if (role.equals("GIVER")) {
            homeLink = request.getContextPath() + "/giver/dashboard.jsp";
        } else if (role.equals("RECYCLER")) {
            homeLink = request.getContextPath() + "/recycler/dashboard.jsp";
        }
    } else {
        homeLink = request.getContextPath() + "/index.jsp";
    }
%>

<!-- Navigation Bar -->
<nav class="navbar navbar-expand-lg navbar-dark bg-success">
    <div class="container">
        <!-- Logo and Brand -->
        <a class="navbar-brand d-flex align-items-center" href="<%= homeLink %>">
            <i class="bi bi-recycle me-2"></i>
            <span>E-Waste Collector</span>
        </a>
        
        <!-- Navbar Toggle Button for Mobile -->
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarMain" 
                aria-controls="navbarMain" aria-expanded="false" aria-label="Toggle navigation">
            <span class="navbar-toggler-icon"></span>
        </button>
        
        <!-- Navbar Links -->
        <div class="collapse navbar-collapse" id="navbarMain">
            <ul class="navbar-nav ms-auto mb-2 mb-lg-0">
                <% if (role == null) { %>
                    <!-- Links for non-logged-in users -->
                    <li class="nav-item">
                        <a class="nav-link" href="<%= request.getContextPath() %>/index.jsp">Home</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="<%= request.getContextPath() %>/login.jsp">Login</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="<%= request.getContextPath() %>/register.jsp">Register</a>
                    </li>
                <% } else if (role.equals("GIVER")) { %>
                    <!-- Links for givers -->
                    <li class="nav-item">
                        <a class="nav-link" href="<%= request.getContextPath() %>/giver/dashboard.jsp">Dashboard</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="<%= request.getContextPath() %>/giver/requestPickup">Request Pickup</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="<%= request.getContextPath() %>/giver/trackStatus">Track Status</a>
                    </li>
                <% } else if (role.equals("RECYCLER")) { %>
                    <!-- Links for recyclers -->
                    <li class="nav-item">
                        <a class="nav-link" href="<%= request.getContextPath() %>/recycler/dashboard.jsp">Dashboard</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="<%= request.getContextPath() %>/recycler/viewRequests">View Requests</a>
                    </li>
                <% } %>
                
                <% if (role != null) { %>
                    <!-- Notification and User Dropdown for logged-in users -->
                    <li class="nav-item dropdown">
                        <a class="nav-link dropdown-toggle" href="#" id="navbarDropdownUser" role="button" 
                           data-bs-toggle="dropdown" aria-expanded="false">
                            <i class="bi bi-person-circle me-1"></i> <%= name %>
                        </a>
                        <ul class="dropdown-menu dropdown-menu-end" aria-labelledby="navbarDropdownUser">
                            <li><a class="dropdown-item" href="<%= request.getContextPath() %>/profile">Profile</a></li>
                            <li><hr class="dropdown-divider"></li>
                            <li><a class="dropdown-item" href="<%= request.getContextPath() %>/logout">Logout</a></li>
                        </ul>
                    </li>
                <% } %>
            </ul>
        </div>
    </div>
</nav>