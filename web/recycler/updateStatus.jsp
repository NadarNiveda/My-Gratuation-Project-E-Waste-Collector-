<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.Date"%>
<%
    // Check if user is logged in and is a RECYCLER
    HttpSession userSession = request.getSession(false);
    if (userSession == null || userSession.getAttribute("userId") == null || 
        !"RECYCLER".equals(userSession.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    
    // Get request attributes
    Integer requestId = (Integer) request.getAttribute("requestId");
    String pickupAddress = (String) request.getAttribute("pickupAddress");
    Date pickupDate = (Date) request.getAttribute("pickupDate");
    String eWasteType = (String) request.getAttribute("eWasteType");
    Double latitude = (Double) request.getAttribute("latitude");
    Double longitude = (Double) request.getAttribute("longitude");
    String currentStatus = (String) request.getAttribute("currentStatus");
    String giverName = (String) request.getAttribute("giverName");
    String giverPhone = (String) request.getAttribute("giverPhone");
    Integer giverId = (Integer) request.getAttribute("giverId");
    
    if (requestId == null) {
        response.sendRedirect(request.getContextPath() + "/recycler/viewRequests");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Update Request Status - E-Waste Collector</title>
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
                <h2>Update Request Status</h2>
                <p class="text-muted mb-0">Manage the status of your assigned pickup request</p>
            </div>
            <a href="viewRequests" class="btn btn-outline-secondary">
                <i class="bi bi-arrow-left"></i> Back to Requests
            </a>
        </div>
        
        <!-- Error Message -->
        <% if (request.getAttribute("error") != null) { %>
            <div class="alert alert-danger alert-dismissible fade show mb-4" role="alert">
                <%= request.getAttribute("error") %>
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        <% } %>
        
        <div class="row">
            <!-- Request Details -->
            <div class="col-lg-6">
                <div class="card border-0 shadow-sm mb-4 mb-lg-0">
                    <div class="card-header bg-white">
                        <h5 class="mb-0">Request Details</h5>
                    </div>
                    <div class="card-body">
                        <div class="mb-3">
                            <h6 class="fw-bold mb-2">Request ID</h6>
                            <p>#<%= requestId %></p>
                        </div>
                        
                        <div class="mb-3">
                            <h6 class="fw-bold mb-2">Giver Information</h6>
                            <p>
                                <strong><%= giverName %></strong><br>
                                <i class="bi bi-telephone"></i> <%= giverPhone %>
                            </p>
                        </div>
                        
                        <div class="mb-3">
                            <h6 class="fw-bold mb-2">E-Waste Type</h6>
                            <p><%= eWasteType %></p>
                        </div>
                        
                        <div class="mb-3">
                            <h6 class="fw-bold mb-2">Pickup Address</h6>
                            <p><%= pickupAddress %></p>
                        </div>
                        
                        <div class="mb-3">
                            <h6 class="fw-bold mb-2">Pickup Date & Time</h6>
                            <p><%= pickupDate %></p>
                        </div>
                        
                        <div class="mb-3">
                            <h6 class="fw-bold mb-2">Current Status</h6>
                            <p>
                                <% 
                                String badgeClass = "";
                                if (currentStatus.equals("PENDING")) {
                                    badgeClass = "bg-warning";
                                } else if (currentStatus.equals("ASSIGNED")) {
                                    badgeClass = "bg-info";
                                } else if (currentStatus.equals("COMPLETED")) {
                                    badgeClass = "bg-success";
                                } else if (currentStatus.equals("REJECTED")) {
                                    badgeClass = "bg-danger";
                                }
                                %>
                                <span class="badge <%= badgeClass %>"><%= currentStatus %></span>
                            </p>
                        </div>
                        
                        <% 
                        Boolean hasValidCoords = (Boolean) request.getAttribute("hasValidCoordinates");
                        if ((hasValidCoords != null && hasValidCoords) || (latitude != null && longitude != null)) { 
                        %>
                            <div class="mb-3 mt-4">
                                <h6 class="fw-bold mb-2">Pickup Location Map:</h6>
                                <div id="inlineMapContainer" style="height: 300px; width: 100%;" class="border rounded">
                                    <!-- Map will be shown here directly -->
                                </div>
                                <p class="small text-muted mt-2">
                                    <i class="bi bi-info-circle"></i> Map shows the exact pickup location for this request.
                                </p>
                                <script>
                                    console.log("Map coordinates available inline: <%= latitude %>, <%= longitude %>");
                                    // Load the map as soon as the page is ready
                                    document.addEventListener("DOMContentLoaded", function() {
                                        try {
                                            console.log("Initializing inline map with: <%= latitude %>, <%= longitude %>");
                                            
                                            if (typeof L === 'undefined') {
                                                throw new Error('Leaflet library not loaded');
                                            }
                                            
                                            // Create the map
                                            var inlineMap = L.map('inlineMapContainer');
                                            
                                            // Add the OpenStreetMap tiles
                                            L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
                                                attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'
                                            }).addTo(inlineMap);
                                            
                                            // Set view and add marker for pickup location
                                            inlineMap.setView([<%= latitude %>, <%= longitude %>], 14);
                                            
                                            // Add marker for pickup location
                                            var marker = L.marker([<%= latitude %>, <%= longitude %>])
                                                .addTo(inlineMap)
                                                .bindPopup('<strong>Pickup Location</strong><br><%= pickupAddress %>');
                                            
                                            // Open popup
                                            marker.openPopup();
                                            
                                            // Force resize to ensure map renders correctly
                                            setTimeout(function() {
                                                inlineMap.invalidateSize();
                                            }, 100);
                                                
                                            console.log("Inline map created successfully");
                                        } catch(e) {
                                            console.error("Error creating inline map:", e);
                                            document.getElementById('inlineMapContainer').innerHTML = 
                                                '<div class="alert alert-danger p-2">Error loading map: ' + e.message + '</div>';
                                        }
                                    });
                                </script>
                            </div>
                        <% } else { %>
                            <div class="alert alert-warning mt-4">
                                <i class="bi bi-exclamation-triangle-fill me-2"></i>
                                No location coordinates available for this pickup request.
                            </div>
                            <script>
                                console.log("No valid coordinates available");
                            </script>
                        <% } %>
                    </div>
                </div>
            </div>
            
            <!-- Status Update Form -->
            <div class="col-lg-6">
                <div class="card border-0 shadow-sm">
                    <div class="card-header bg-white">
                        <h5 class="mb-0">Update Status</h5>
                    </div>
                    <div class="card-body">
                        <form action="updateStatus" method="post">
                            <input type="hidden" name="requestId" value="<%= requestId %>">
                            <input type="hidden" name="giverId" value="<%= giverId %>">
                            
                            <div class="mb-4">
                                <label for="status" class="form-label">New Status</label>
                                <select class="form-select form-select-lg" id="status" name="status" required>
                                    <option value="" disabled>Select new status</option>
                                    <option value="ASSIGNED" <%= currentStatus.equals("PENDING") ? "selected" : "" %>>ASSIGNED - Ready for pickup</option>
                                    <option value="COMPLETED" <%= currentStatus.equals("ASSIGNED") ? "selected" : "" %>>COMPLETED - Pickup completed</option>
                                    <option value="REJECTED">REJECTED - Cannot pickup</option>
                                </select>
                            </div>
                            
                            <div class="alert alert-info mb-4">
                                <div class="d-flex">
                                    <div class="me-2">
                                        <i class="bi bi-info-circle-fill"></i>
                                    </div>
                                    <div>
                                        <strong>Status Information:</strong>
                                        <ul class="mb-0 mt-1">
                                            <li><strong>ASSIGNED</strong> - You've accepted the request and will pick up the e-waste.</li>
                                            <li><strong>COMPLETED</strong> - The e-waste has been picked up successfully.</li>
                                            <li><strong>REJECTED</strong> - You cannot fulfill this pickup request.</li>
                                        </ul>
                                    </div>
                                </div>
                            </div>
                            
                            <div class="d-grid">
                                <button type="submit" class="btn btn-success btn-lg">
                                    <i class="bi bi-check-circle"></i> Update Status
                                </button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
        
        <!-- Map Modal -->
        <div class="modal fade" id="mapModal" tabindex="-1" aria-labelledby="mapModalLabel" aria-hidden="true">
            <div class="modal-dialog modal-lg">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title" id="mapModalLabel">Pickup Location</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <div id="locationMap" style="height: 400px; width: 100%;" class="border rounded">
                            <!-- Map will be loaded here -->
                        </div>
                        <div id="mapStatus" class="mt-2 small text-muted">
                            <!-- Map status messages will appear here -->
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
            
            console.log("Opening map with coordinates:", latitude, longitude);
            
            // Initialize the map immediately
            initializeMap(latitude, longitude);
            
            // Get the modal element and show it
            const mapModal = new bootstrap.Modal(document.getElementById('mapModal'));
            mapModal.show();
        }
        
        // Initialize map with coordinates
        function initializeMap(latitude, longitude) {
            console.log("Initializing map with coordinates:", latitude, longitude);
            
            // Attach event listener for modal shown event
            const modalElement = document.getElementById('mapModal');
            
            // Remove any existing event listeners to prevent duplicates
            const newModalElement = modalElement.cloneNode(true);
            modalElement.parentNode.replaceChild(newModalElement, modalElement);
            
            // Add event listener to the new element
            newModalElement.addEventListener('shown.bs.modal', function(event) {
                console.log("Modal shown, initializing map now");
                
                // Get the map container
                const mapContainer = document.getElementById('locationMap');
                
                // Clear the container
                mapContainer.innerHTML = '';
                
                // Create map with a timeout to ensure modal is fully visible
                setTimeout(function() {
                    try {
                        console.log("Creating Leaflet map with:", latitude, longitude);
                        
                        // Create the map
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
                            
                        // Force resize to ensure map renders correctly
                        map.invalidateSize();
                        console.log("Map created successfully");
                    } catch(e) {
                        console.error("Error creating map:", e);
                        mapContainer.innerHTML = '<div class="alert alert-danger">Error loading map: ' + e.message + '</div>';
                    }
                }, 500);
            });
        }
        
        // Function to get directions using leaflet
        function getDirections() {
            if (!currentLat || !currentLng) {
                alert("Location coordinates are not available");
                return;
            }
            
            // Get current location and calculate route using browser's geolocation API
            navigator.geolocation.getCurrentPosition(
                // Success callback
                function(position) {
                    const userLat = position.coords.latitude;
                    const userLng = position.coords.longitude;
                    
                    console.log("User location:", userLat, userLng);
                    console.log("Destination:", currentLat, currentLng);
                    
                    // Show loading indicator
                    document.getElementById('locationMap').innerHTML = `
                        <div class="d-flex align-items-center justify-content-center h-100">
                            <div class="text-center">
                                <div class="spinner-border text-primary" role="status">
                                    <span class="visually-hidden">Loading...</span>
                                </div>
                                <p class="mt-3">Calculating route...</p>
                            </div>
                        </div>
                    `;
                    
                    // Calculate distance and duration
                    const distance = calculateMockDistance(userLat, userLng, currentLat, currentLng);
                    const duration = calculateMockDuration(userLat, userLng, currentLat, currentLng);
                    
                    // Create new map for directions
                    map = L.map('locationMap').setView([userLat, userLng], 12);
                    
                    // Add the OpenStreetMap tiles
                    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
                        attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'
                    }).addTo(map);
                    
                    // Add marker for current location
                    L.marker([userLat, userLng])
                        .addTo(map)
                        .bindPopup('Your Location')
                        .openPopup();
                    
                    // Add marker for pickup location
                    L.marker([currentLat, currentLng])
                        .addTo(map)
                        .bindPopup('Pickup Location');
                    
                    // Draw a line between the two points
                    L.polyline([
                        [userLat, userLng],
                        [currentLat, currentLng]
                    ], {color: 'blue', weight: 3}).addTo(map);
                    
                    // Fit map to show both markers
                    const bounds = L.latLngBounds([
                        [userLat, userLng],
                        [currentLat, currentLng]
                    ]);
                    map.fitBounds(bounds, {padding: [50, 50]});
                    
                    // Create route info container if it doesn't exist
                    let routeInfoContainer = document.getElementById('routeInfo');
                    if (!routeInfoContainer) {
                        routeInfoContainer = document.createElement('div');
                        routeInfoContainer.id = 'routeInfo';
                        routeInfoContainer.className = 'mt-3 p-3 bg-light rounded';
                        document.querySelector('#mapModal .modal-body').appendChild(routeInfoContainer);
                    }
                    
                    // Display route information
                    routeInfoContainer.innerHTML = `
                        <h6 class="mb-2">Route Information:</h6>
                        <div class="d-flex justify-content-between">
                            <div>
                                <i class="bi bi-rulers me-1"></i> Distance: <strong>${formatDistance(distance)}</strong>
                            </div>
                            <div>
                                <i class="bi bi-clock me-1"></i> Est. Time: <strong>${formatDuration(duration)}</strong>
                            </div>
                        </div>
                    `;
                },
                // Error callback
                function(error) {
                    console.error("Geolocation error:", error);
                    alert("Error getting your location: " + error.message);
                }
            );
        }
    </script>
    <script src="../js/main.js"></script>
</body>
</html>
