<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List, java.util.Map, java.util.Date"%>
<%
    // Check if user is logged in and is a GIVER
    HttpSession userSession = request.getSession(false);
    if (userSession == null || userSession.getAttribute("userId") == null || 
        !"GIVER".equals(userSession.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    
    List<Map<String, Object>> requests = (List<Map<String, Object>>) request.getAttribute("requests");
    String statusFilter = (String) request.getAttribute("statusFilter");
    
    if (requests == null) {
        response.sendRedirect(request.getContextPath() + "/giver/trackStatus");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Track Pickup Status - E-Waste Collector</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    <link rel="stylesheet" href="../css/style.css">
</head>
<body class="bg-light">
    <!-- Include Header -->
    <jsp:include page="../common/header.jsp" />
    
    <div class="container py-4">
        <!-- Page Header -->
        <div class="d-flex align-items-center justify-content-between mb-4">
            <div>
                <h2>Track Pickup Status</h2>
                <p class="text-muted mb-0">Monitor the status of your e-waste pickup requests</p>
            </div>
            <a href="dashboard.jsp" class="btn btn-outline-secondary">
                <i class="bi bi-arrow-left"></i> Back to Dashboard
            </a>
        </div>
        
        <!-- Filter Section -->
        <div class="card border-0 shadow-sm mb-4">
            <div class="card-body p-3">
                <form action="trackStatus" method="get" class="row g-2 align-items-center">
                    <div class="col-md-3">
                        <label for="status" class="form-label">Filter by Status:</label>
                        <select class="form-select" id="status" name="status" onchange="this.form.submit()">
                            <option value="ALL" <%= statusFilter.equals("ALL") ? "selected" : "" %>>All Requests</option>
                            <option value="PENDING" <%= statusFilter.equals("PENDING") ? "selected" : "" %>>Pending</option>
                            <option value="ASSIGNED" <%= statusFilter.equals("ASSIGNED") ? "selected" : "" %>>Assigned</option>
                            <option value="COMPLETED" <%= statusFilter.equals("COMPLETED") ? "selected" : "" %>>Completed</option>
                            <option value="REJECTED" <%= statusFilter.equals("REJECTED") ? "selected" : "" %>>Rejected</option>
                        </select>
                    </div>
                    <div class="col-md-9 text-md-end mt-md-4">
                        <span class="text-muted">Showing <%= requests.size() %> result<%= requests.size() != 1 ? "s" : "" %></span>
                    </div>
                </form>
            </div>
        </div>
        
        <!-- Requests List -->
        <% if (requests.isEmpty()) { %>
            <div class="card border-0 shadow-sm">
                <div class="card-body text-center py-5">
                    <i class="bi bi-inbox text-muted" style="font-size: 3rem;"></i>
                    <h3 class="mt-3">No Pickup Requests Found</h3>
                    <p class="text-muted">You don't have any pickup requests with this status.</p>
                    <a href="requestPickup" class="btn btn-success mt-2">
                        <i class="bi bi-plus-circle"></i> Create a Pickup Request
                    </a>
                </div>
            </div>
        <% } else { %>
            <div class="row gy-4">
                <% for (Map<String, Object> pickupRequest : requests) { %>
                    <div class="col-lg-6">
                        <div class="card border-0 shadow-sm h-100">
                            <div class="card-body">
                                <div class="d-flex justify-content-between align-items-start mb-3">
                                    <div>
                                        <h5 class="card-title">Request #<%= pickupRequest.get("requestId") %></h5>
                                        <p class="text-muted mb-0">
                                            <i class="bi bi-trash3"></i> <%= pickupRequest.get("eWasteType") %>
                                        </p>
                                    </div>
                                    <% 
                                    String status = (String) pickupRequest.get("status");
                                    String badgeClass = "";
                                    String iconClass = "";
                                    
                                    if (status.equals("PENDING")) {
                                        badgeClass = "bg-warning";
                                        iconClass = "bi-hourglass-split";
                                    } else if (status.equals("ASSIGNED")) {
                                        badgeClass = "bg-info";
                                        iconClass = "bi-truck";
                                    } else if (status.equals("COMPLETED")) {
                                        badgeClass = "bg-success";
                                        iconClass = "bi-check-circle";
                                    } else if (status.equals("REJECTED")) {
                                        badgeClass = "bg-danger";
                                        iconClass = "bi-x-circle";
                                    }
                                    %>
                                    <span class="badge <%= badgeClass %> d-flex align-items-center">
                                        <i class="bi <%= iconClass %> me-1"></i> <%= status %>
                                    </span>
                                </div>
                                
                                <div class="mb-3">
                                    <h6 class="mb-1">Pickup Address:</h6>
                                    <p class="mb-0"><%= pickupRequest.get("pickupAddress") %></p>
                                </div>
                                
                                <div class="mb-3">
                                    <h6 class="mb-1">Pickup Date & Time:</h6>
                                    <p class="mb-0">
                                        <%= pickupRequest.get("pickupDate") %>
                                    </p>
                                </div>
                                
                                <div class="mb-3">
                                    <h6 class="mb-1">Recycler Details:</h6>
                                    <p class="mb-0">
                                        <strong><%= pickupRequest.get("recyclerName") %></strong><br>
                                        <i class="bi bi-telephone"></i> <%= pickupRequest.get("recyclerPhone") %>
                                    </p>
                                </div>
                                
                                <% if (pickupRequest.get("hasValidCoordinates") != null && (boolean)pickupRequest.get("hasValidCoordinates")) { 
                                    Double lat = (Double)pickupRequest.get("latitude");
                                    Double lng = (Double)pickupRequest.get("longitude");
                                    String btnId = "viewMapBtn_" + pickupRequest.get("requestId");
                                %>
                                    <div class="mt-3">
                                        <button type="button" class="btn btn-sm btn-outline-primary" id="<%= btnId %>">
                                            <i class="bi bi-geo-alt"></i> View on Map
                                        </button>
                                        <script>
                                            document.getElementById("<%= btnId %>").addEventListener("click", function() {
                                                viewOnMap(<%= lat %>, <%= lng %>);
                                            });
                                        </script>
                                    </div>
                                <% } else { %>
                                    <div class="mt-3">
                                        <span class="badge bg-light text-muted">
                                            <i class="bi bi-geo-alt-fill"></i> No map location available
                                        </span>
                                    </div>
                                <% } %>
                            </div>
                        </div>
                    </div>
                <% } %>
            </div>
        <% } %>
        
        <!-- Map Modal -->
        <div class="modal fade" id="mapModal" tabindex="-1" aria-labelledby="mapModalLabel" aria-hidden="true">
            <div class="modal-dialog modal-lg">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title" id="mapModalLabel">Pickup Location</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <div id="locationMap" style="height: 400px;" class="border rounded">
                            <!-- Map will be loaded here -->
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Close</button>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <!-- Include Footer -->
    <jsp:include page="../common/footer.jsp" />
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.3/dist/leaflet.css" integrity="sha256-kLaT2GOSpHechhsozzB+flnD+zUyjE2LlfWPgU04xyI=" crossorigin=""/>
    <script src="https://unpkg.com/leaflet@1.9.3/dist/leaflet.js" integrity="sha256-WBkoXOwTeyKclOHuWtc+i2uENFpDZ9YPdf5Hf+D7ewM=" crossorigin=""></script>
    <script src="../js/maps.js"></script>
    <script>
        let map;
        let currentLat, currentLng;
        
        // Function to view location on map
        function viewOnMap(latitude, longitude) {
            currentLat = latitude;
            currentLng = longitude;
            
            console.log("Opening map with coordinates:", latitude, longitude);
            
            const mapModal = new bootstrap.Modal(document.getElementById('mapModal'));
            mapModal.show();
            
            // Handle modal being shown and initialize map
            document.getElementById('mapModal').addEventListener('shown.bs.modal', function () {
                console.log("Modal shown, initializing map");
                
                // Always recreate the map to ensure it shows correctly
                document.getElementById('locationMap').innerHTML = '';
                
                // Create a map centered on pickup location with a small timeout to ensure the modal is fully visible
                setTimeout(function() {
                    console.log("Creating map with coordinates:", latitude, longitude);
                    
                    try {
                        map = L.map('locationMap').setView([latitude, longitude], 13);
                        
                        // Add the OpenStreetMap tiles
                        L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
                            attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'
                        }).addTo(map);
                        
                        // Add marker for pickup location
                        L.marker([latitude, longitude])
                            .addTo(map)
                            .bindPopup('Pickup Location')
                            .openPopup();
                            
                        console.log("Map created successfully");
                    } catch(e) {
                        console.error("Error creating map:", e);
                        document.getElementById('locationMap').innerHTML = '<div class="alert alert-danger">Error loading map: ' + e.message + '</div>';
                    }
                }, 300);
            });
        }
    </script>
    <script src="../js/main.js"></script>
</body>
</html>
