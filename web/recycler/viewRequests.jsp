<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List, java.util.Map, java.util.Date"%>
<%
    // Check if user is logged in and is a RECYCLER
    HttpSession userSession = request.getSession(false);
    if (userSession == null || userSession.getAttribute("userId") == null || 
        !"RECYCLER".equals(userSession.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    
    List<Map<String, Object>> requests = (List<Map<String, Object>>) request.getAttribute("requests");
    String statusFilter = (String) request.getAttribute("statusFilter");
    
    if (requests == null) {
        response.sendRedirect(request.getContextPath() + "/recycler/viewRequests");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>View Pickup Requests - E-Waste Collector</title>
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
                <h2>View Pickup Requests</h2>
                <p class="text-muted mb-0">Manage and update the status of your assigned pickup requests</p>
            </div>
            <a href="dashboard.jsp" class="btn btn-outline-secondary">
                <i class="bi bi-arrow-left"></i> Back to Dashboard
            </a>
        </div>
        
        <!-- Success Message -->
        <% if (request.getParameter("success") != null) { %>
            <div class="alert alert-success alert-dismissible fade show mb-4" role="alert">
                <%= request.getParameter("success") %>
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        <% } %>
        
        <!-- Error Message -->
        <% if (request.getAttribute("error") != null) { %>
            <div class="alert alert-danger alert-dismissible fade show mb-4" role="alert">
                <%= request.getAttribute("error") %>
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        <% } %>
        
        <!-- Filter Section -->
        <div class="card border-0 shadow-sm mb-4">
            <div class="card-body p-3">
                <form action="viewRequests" method="get" class="row g-2 align-items-center">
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
                </div>
            </div>
        <% } else { %>
            <div class="card border-0 shadow-sm">
                <div class="table-responsive">
                    <table class="table table-hover mb-0">
                        <thead class="table-light">
                            <tr>
                                <th>Request ID</th>
                                <th>Giver</th>
                                <th>E-Waste Type</th>
                                <th>Pickup Address</th>
                                <th>Pickup Date</th>
                                <th>Status</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Map<String, Object> pickupRequest : requests) { %>
                                <tr>
                                    <td>#<%= pickupRequest.get("requestId") %></td>
                                    <td>
                                        <%= pickupRequest.get("giverName") %><br>
                                        <small class="text-muted"><%= pickupRequest.get("giverPhone") %></small>
                                    </td>
                                    <td><%= pickupRequest.get("eWasteType") %></td>
                                    <td><%= pickupRequest.get("pickupAddress") %></td>
                                    <td><%= pickupRequest.get("pickupDate") %></td>
                                    <td>
                                        <% 
                                        String status = (String) pickupRequest.get("status");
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
                                        <div class="d-flex gap-2">
                                            <a href="updateStatus?requestId=<%= pickupRequest.get("requestId") %>" class="btn btn-sm btn-primary">
                                                Update Status
                                            </a>
                                            <% if (pickupRequest.get("hasValidCoordinates") != null && (boolean)pickupRequest.get("hasValidCoordinates")) { %>
                                                <button type="button" class="btn btn-sm btn-outline-secondary" onclick="viewOnMap(<%= pickupRequest.get("latitude") %>, <%= pickupRequest.get("longitude") %>)">
                                                    <i class="bi bi-geo-alt"></i>
                                                </button>
                                            <% } %>
                                        </div>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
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
        let currentLat, currentLng;
        let map;
        
        // Function to view location on map
        function viewOnMap(latitude, longitude) {
            currentLat = latitude;
            currentLng = longitude;
            
            const mapModal = new bootstrap.Modal(document.getElementById('mapModal'));
            mapModal.show();
            
            // Handle modal being shown and initialize map
            document.getElementById('mapModal').addEventListener('shown.bs.modal', function () {
                console.log("Map modal shown, initializing map with coordinates:", latitude, longitude);
                // Initialize map with location marker if not already initialized
                setTimeout(function() {
                    if (!map) {
                        // Create a map centered on pickup location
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
                    } else {
                        // If map exists, invalidate size to handle modal resize
                        map.invalidateSize();
                        map.setView([latitude, longitude], 13);
                    }
                }, 300);
            });
        }
        
        // Function to get directions using leaflet
        function getDirections() {
            if (!currentLat || !currentLng) {
                alert("Location coordinates are not available");
                return;
            }
            
            // Get current location and calculate route
            navigator.geolocation.getCurrentPosition(
                // Success callback
                function(position) {
                    const userLat = position.coords.latitude;
                    const userLng = position.coords.longitude;
                    
                    console.log("User location:", userLat, userLng);
                    console.log("Destination:", currentLat, currentLng);
                    
                    // Clear existing map and recreate
                    document.getElementById('locationMap').innerHTML = '';
                    map = L.map('locationMap').setView([(userLat + currentLat) / 2, (userLng + currentLng) / 2], 11);
                    
                    // Add the OpenStreetMap tiles
                    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
                        attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'
                    }).addTo(map);
                    
                    // Add markers for both locations
                    L.marker([userLat, userLng])
                        .addTo(map)
                        .bindPopup('Your Location')
                        .openPopup();
                        
                    L.marker([currentLat, currentLng])
                        .addTo(map)
                        .bindPopup('Pickup Location');
                    
                    // Draw a simple line between points
                    const routeLine = L.polyline([
                        [userLat, userLng],
                        [currentLat, currentLng]
                    ], {color: 'blue', weight: 5, opacity: 0.7}).addTo(map);
                    
                    // Fit map to bounds
                    map.fitBounds(routeLine.getBounds(), {padding: [30, 30]});
                    
                    // Calculate mock distance and duration directly
                    const distance = calculateMockDistance(userLat, userLng, currentLat, currentLng);
                    const duration = calculateMockDuration(userLat, userLng, currentLat, currentLng);
                    
                    // Format values for display
                    const formattedDistance = formatDistance(distance);
                    const formattedDuration = formatDuration(duration);
                    
                    // Remove any existing route info
                    const existingInfo = document.querySelector('.route-info');
                    if (existingInfo) {
                        existingInfo.remove();
                    }
                    
                    // Add route info below map
                    const infoElement = document.createElement('div');
                    infoElement.className = 'mt-3 p-3 bg-light rounded route-info';
                    infoElement.innerHTML = `
                        <h6 class="mb-2">Route Information:</h6>
                        <div class="d-flex justify-content-between">
                            <div>
                                <i class="bi bi-rulers me-1"></i> Distance: <strong>${formattedDistance}</strong>
                            </div>
                            <div>
                                <i class="bi bi-clock me-1"></i> Est. Time: <strong>${formattedDuration}</strong>
                            </div>
                        </div>
                    `;
                    
                    document.getElementById('locationMap').parentNode.appendChild(infoElement);
                },
                // Error callback
                function(error) {
                    alert("Error getting your location: " + error.message);
                }
            );
        }
    </script>
    <script src="../js/main.js"></script>
</body>
</html>
