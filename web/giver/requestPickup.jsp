<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List, java.util.Map"%>
<%
    // Check if user is logged in and is a GIVER
    HttpSession userSession = request.getSession(false);
    if (userSession == null || userSession.getAttribute("userId") == null || 
        !"GIVER".equals(userSession.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    
    List<Map<String, String>> recyclers = (List<Map<String, String>>) request.getAttribute("recyclers");
    if (recyclers == null) {
        response.sendRedirect(request.getContextPath() + "/giver/requestPickup");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Request E-Waste Pickup - E-Waste Collector</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css" integrity="sha256-p4NxAoJBhIIN+hmNHrzRCf9tD/miZyoHS5obTRR9BMY=" crossorigin="">
    <link rel="stylesheet" href="../css/style.css">
    <style>
        .map-container {
            height: 400px;
            border-radius: 0.375rem;
            overflow: hidden;
        }
    </style>
</head>
<body class="bg-light">
    <!-- Include Header -->
    <jsp:include page="../common/header.jsp" />
    
    <div class="container py-4">
        <!-- Page Header -->
        <div class="d-flex align-items-center justify-content-between mb-4">
            <div>
                <h2>Request E-Waste Pickup</h2>
                <p class="text-muted mb-0">Fill in the details to schedule a pickup with a recycler</p>
            </div>
            <a href="dashboard.jsp" class="btn btn-outline-secondary">
                <i class="bi bi-arrow-left"></i> Back to Dashboard
            </a>
        </div>
        
        <!-- Error Message -->
        <% if (request.getAttribute("error") != null) { %>
            <div class="alert alert-danger alert-dismissible fade show mb-4" role="alert">
                <%= request.getAttribute("error") %>
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        <% } %>
        
        <!-- Request Form -->
        <div class="card border-0 shadow-sm">
            <div class="card-body p-4">
                <form action="requestPickup" method="post" id="pickupForm">
                    <!-- Select Recycler -->
                    <div class="mb-4">
                        <label for="recyclerId" class="form-label">Select Recycler</label>
                        <select class="form-select" id="recyclerId" name="recyclerId" required>
                            <option value="" selected disabled>-- Choose a recycler --</option>
                            <% for (Map<String, String> recycler : recyclers) { %>
                                <option value="<%= recycler.get("id") %>">
                                    <%= recycler.get("name") %> - <%= recycler.get("serviceArea") %>
                                </option>
                            <% } %>
                        </select>
                        <div class="form-text">
                            Choose a recycler who serves your area for faster pickup
                        </div>
                    </div>
                    
                    <div class="row mb-4">
                        <!-- E-Waste Type -->
                        <div class="col-md-6 mb-3 mb-md-0">
                            <label for="eWasteType" class="form-label">E-Waste Type</label>
                            <select class="form-select" id="eWasteType" name="eWasteType" required>
                                <option value="" selected disabled>-- Select type --</option>
                                <option value="Computers & Laptops">Computers & Laptops</option>
                                <option value="Mobile Phones">Mobile Phones</option>
                                <option value="Tablets & E-readers">Tablets & E-readers</option>
                                <option value="TVs & Monitors">TVs & Monitors</option>
                                <option value="Computer Peripherals">Computer Peripherals</option>
                                <option value="Batteries">Batteries</option>
                                <option value="Mixed Electronics">Mixed Electronics</option>
                                <option value="Household Appliances">Household Appliances</option>
                                <option value="Other">Other</option>
                            </select>
                        </div>
                        
                        <!-- Pickup Date -->
                        <div class="col-md-6">
                            <label for="pickupDate" class="form-label">Preferred Pickup Date & Time</label>
                            <input type="datetime-local" class="form-control" id="pickupDate" name="pickupDate" required>
                            <div class="form-text">
                                Schedule at least 24 hours in advance
                            </div>
                        </div>
                    </div>
                    
                    <!-- Pickup Address -->
                    <div class="mb-4">
                        <label for="pickupAddress" class="form-label">Pickup Address</label>
                        <div class="input-group">
                            <textarea class="form-control" id="pickupAddress" name="pickupAddress" rows="3" placeholder="Enter your complete pickup address" required></textarea>
                            <button class="btn btn-outline-secondary" type="button" id="showOnMap">
                                <i class="bi bi-map"></i> Show on Map
                            </button>
                        </div>
                    </div>
                    
                    <!-- Location Map -->
                    <div class="mb-4">
                        <label class="form-label">Pickup Location Map</label>
                        <div id="map" style="height: 300px;" class="border rounded"></div>
                        <input type="hidden" id="latitude" name="latitude">
                        <input type="hidden" id="longitude" name="longitude">
                        <div class="form-text">
                            You can select a location by entering your address and clicking "Show on Map"
                        </div>
                    </div>
                    
                    <!-- Submit Button -->
                    <div class="d-grid">
                        <button type="submit" class="btn btn-success btn-lg">
                            <i class="bi bi-send"></i> Submit Pickup Request
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>
    
    <!-- Include Footer -->
    <jsp:include page="../common/footer.jsp" />
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js" integrity="sha256-20nQCchB9co0qIjJZRGuk2/Z9VM+kNiyxNV1lvTlZBo=" crossorigin=""></script>
    <script src="../js/maps.js"></script>
    <script>
        // Set minimum date for pickup (at least tomorrow)
        document.addEventListener('DOMContentLoaded', function() {
            const tomorrow = new Date();
            tomorrow.setDate(tomorrow.getDate() + 1);
            tomorrow.setHours(9, 0, 0, 0);
            
            const pickupDateInput = document.getElementById('pickupDate');
            pickupDateInput.min = tomorrow.toISOString().slice(0, 16);
            
            // Initialize map container with clickable functionality
            initMap('map');
            
            // Handle "Show on Map" button for address geocoding
            document.getElementById('showOnMap').addEventListener('click', function() {
                const address = document.getElementById('pickupAddress').value.trim();
                
                if (!address) {
                    alert('Please enter an address first');
                    return;
                }
                
                // Show loading indicator on map
                const mapContainer = document.getElementById('map');
                if (mapContainer) {
                    mapContainer.innerHTML = `
                        <div class="d-flex align-items-center justify-content-center h-100 bg-light">
                            <div class="text-center">
                                <div class="spinner-border text-primary" role="status">
                                    <span class="visually-hidden">Finding address location...</span>
                                </div>
                                <p class="mt-3">Locating address on map...</p>
                            </div>
                        </div>
                    `;
                }
                
                // Use geocoding function from maps.js
                geocodeAddress(address, function(result, error) {
                    if (error || !result) {
                        alert('Could not find location for this address. Please check your address and try again.');
                        initMap('map'); // Reset map
                        return;
                    }
                    
                    // Set latitude and longitude in hidden fields
                    document.getElementById('latitude').value = result.lat;
                    document.getElementById('longitude').value = result.lng;
                    
                    // Update map with the geocoded location
                    initMap('map', result.lat, result.lng, 15);
                    
                    // Show success message
                    const addressTextarea = document.getElementById('pickupAddress');
                    if (addressTextarea) {
                        addressTextarea.classList.add('is-valid');
                        // Add a small success indicator
                        document.getElementById('showOnMap').innerHTML = '<i class="bi bi-check-circle-fill text-success"></i> Location Found';
                        // Reset the button text after 3 seconds
                        setTimeout(() => {
                            document.getElementById('showOnMap').innerHTML = '<i class="bi bi-map"></i> Show on Map';
                            addressTextarea.classList.remove('is-valid');
                        }, 3000);
                    }
                });
            });
            
            // No longer using the "Use My Location" button - removed this code
        });
    </script>
    <script src="../js/main.js"></script>
</body>
</html>
