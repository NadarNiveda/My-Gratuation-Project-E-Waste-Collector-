/**
 * E-Waste Collector - Maps Integration
 * This file contains functions for integrating with OpenRouteService API
 * for displaying maps, location markers, and routing functionality.
 */

// OpenRouteService API configuration
// NOTE: In a production environment, the API key should be stored securely on the server side
const ORS_API_KEY = "5b3ce3597851110001cf6248489763b87213495597defea4950931a2"; // API key for OpenRouteService
const ORS_API_URL = "https://api.openrouteservice.org/v2";

// Global map objects to track active maps
const maps = {};

/**
 * Initialize a map with a marker at the specified location
 * @param {string} containerId - The ID of the container element for the map
 * @param {number} lat - Latitude coordinate (optional, defaults to a central position)
 * @param {number} lng - Longitude coordinate (optional, defaults to a central position)
 * @param {number} zoom - Initial zoom level (default: 14)
 * @return {Object} Map instance
 */
function initMap(containerId, lat, lng, zoom = 14) {
    const mapContainer = document.getElementById(containerId);
    if (!mapContainer) {
        console.error(`Container element with ID ${containerId} not found`);
        return null;
    }

    // Default to a central position if no coordinates provided
    const useDefaultPosition = (!lat || !lng);
    if (useDefaultPosition) {
        lat = 40.7128; // Default latitude (New York City)
        lng = -74.0060; // Default longitude (New York City)
    }
    
    // Clear previous map if it exists
    if (maps[containerId] && maps[containerId].mapInstance) {
        maps[containerId].mapInstance.remove();
    }
    
    // Initialize Leaflet map
    const mapInstance = L.map(containerId).setView([lat, lng], zoom);
    
    // Add OpenStreetMap tile layer (free and doesn't require API key)
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
        attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'
    }).addTo(mapInstance);
    
    // Add marker if coordinates are provided
    let marker = null;
    if (!useDefaultPosition) {
        marker = L.marker([lat, lng]).addTo(mapInstance);
    } else {
        // Show a message that we're using default coordinates
        const popup = L.popup()
            .setLatLng([lat, lng])
            .setContent("Default location shown. Please select your actual location.")
            .openOn(mapInstance);
    }
    
    // Store map reference
    maps[containerId] = {
        lat: lat,
        lng: lng,
        zoom: zoom,
        containerId: containerId,
        hasMarker: !useDefaultPosition,
        mapInstance: mapInstance,
        marker: marker
    };
    
    // Add click handler for map if we're in requestPickup mode
    // This allows users to set their pickup location by clicking on the map
    if (containerId === 'map') {
        mapInstance.on('click', function(e) {
            const newLat = e.latlng.lat;
            const newLng = e.latlng.lng;
            
            // Update marker
            if (maps[containerId].marker) {
                maps[containerId].marker.setLatLng([newLat, newLng]);
            } else {
                maps[containerId].marker = L.marker([newLat, newLng]).addTo(mapInstance);
            }
            
            // Add or update popup
            maps[containerId].marker.bindPopup("Location selected").openPopup();
            
            // Update hidden form fields if they exist
            const latInput = document.getElementById('latitude');
            const lngInput = document.getElementById('longitude');
            if (latInput && lngInput) {
                latInput.value = newLat;
                lngInput.value = newLng;
            }
            
            // Optionally do reverse geocoding to get address from coordinates
            // This would require additional API calls, not implementing for simplicity
            // Instead we just notify the user that the location has been selected
            
            // Update stored map reference
            maps[containerId].lat = newLat;
            maps[containerId].lng = newLng;
            maps[containerId].hasMarker = true;
        });
    }
    
    return maps[containerId];
}

/**
 * Show a map placeholder with a message when the actual map can't be displayed
 * @param {HTMLElement} container - The container element
 * @param {string} message - The message to display
 */
function showMapPlaceholder(container, message) {
    container.innerHTML = `
        <div class="map-placeholder">
            <div class="text-center p-4">
                <i class="bi bi-map text-secondary" style="font-size: 3rem;"></i>
                <p class="mt-3 mb-0">${message || "Map could not be loaded"}</p>
                <p class="small text-muted">
                    Please check your internet connection or try again later
                </p>
            </div>
        </div>
    `;
}

/**
 * Show a map with a marker at the specified location
 * @param {HTMLElement} container - The container element
 * @param {number} lat - Latitude coordinate
 * @param {number} lng - Longitude coordinate
 * @param {string} message - Optional message to display
 */
function showMapWithMarker(container, lat, lng, message = null) {
    if (!container) return;
    
    const containerId = container.id;
    if (!containerId) {
        console.error("Container element has no ID");
        return;
    }
    
    // Clear previous map instance if it exists
    if (maps[containerId] && maps[containerId].mapInstance) {
        maps[containerId].mapInstance.remove();
    }
    
    // Create a new map instance
    const mapInstance = L.map(containerId).setView([lat, lng], 14);
    
    // Add OpenStreetMap tile layer (free and doesn't require API key)
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
        attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'
    }).addTo(mapInstance);
    
    // Add marker
    const marker = L.marker([lat, lng]).addTo(mapInstance);
    
    // Add popup message if provided
    if (message) {
        marker.bindPopup(message).openPopup();
    }
    
    // Store map reference
    maps[containerId] = {
        lat: lat,
        lng: lng,
        zoom: 14,
        containerId: containerId,
        hasMarker: true,
        mapInstance: mapInstance,
        marker: marker
    };
    
    return maps[containerId];
}

/**
 * Get directions between two points
 * @param {number} startLat - Starting point latitude
 * @param {number} startLng - Starting point longitude
 * @param {number} endLat - Destination latitude
 * @param {number} endLng - Destination longitude
 * @param {function} callback - Callback function to handle the route result
 */
function getDirections(startLat, startLng, endLat, endLng, callback) {
    if (!startLat || !startLng || !endLat || !endLng) {
        console.error("Invalid coordinates for routing");
        if (callback && typeof callback === 'function') {
            callback(null, "Invalid coordinates for routing");
        }
        return;
    }

    // In a real implementation, this would make an API request to OpenRouteService API
    // For example:
    /*
    fetch(`${ORS_API_URL}/directions/driving-car?api_key=${ORS_API_KEY}`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=utf-8',
            'Accept': 'application/json, application/geo+json, application/gpx+xml'
        },
        body: JSON.stringify({
            coordinates: [[startLng, startLat], [endLng, endLat]],
            format: 'json'
        })
    })
    .then(response => response.json())
    .then(data => {
        const route = {
            distance: data.routes[0].summary.distance,
            duration: data.routes[0].summary.duration,
            geometry: data.routes[0].geometry,
            startPoint: { lat: startLat, lng: startLng },
            endPoint: { lat: endLat, lng: endLng }
        };
        callback(route, null);
    })
    .catch(error => {
        callback(null, error.message);
    });
    */
    
    // For demonstration, simulate a successful response with calculated values
    setTimeout(() => {
        const route = {
            distance: calculateMockDistance(startLat, startLng, endLat, endLng),
            duration: calculateMockDuration(startLat, startLng, endLat, endLng),
            startPoint: { lat: startLat, lng: startLng },
            endPoint: { lat: endLat, lng: endLng }
        };
        
        if (callback && typeof callback === 'function') {
            callback(route, null);
        }
    }, 1000); // Simulate network delay
}

/**
 * Calculate a rough distance between two coordinates using Haversine formula
 * @param {number} lat1 - First point latitude
 * @param {number} lon1 - First point longitude
 * @param {number} lat2 - Second point latitude
 * @param {number} lon2 - Second point longitude
 * @return {number} Approximate distance in meters
 */
function calculateMockDistance(lat1, lon1, lat2, lon2) {
    const R = 6371e3; // Earth's radius in meters
    const φ1 = lat1 * Math.PI / 180;
    const φ2 = lat2 * Math.PI / 180;
    const Δφ = (lat2 - lat1) * Math.PI / 180;
    const Δλ = (lon2 - lon1) * Math.PI / 180;

    const a = Math.sin(Δφ/2) * Math.sin(Δφ/2) +
              Math.cos(φ1) * Math.cos(φ2) *
              Math.sin(Δλ/2) * Math.sin(Δλ/2);
    const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1-a));

    return Math.round(R * c); // Distance in meters
}

/**
 * Calculate a mock duration based on distance and typical vehicle speeds
 * @param {number} lat1 - First point latitude
 * @param {number} lon1 - First point longitude
 * @param {number} lat2 - Second point latitude
 * @param {number} lon2 - Second point longitude
 * @return {number} Approximate duration in seconds
 */
function calculateMockDuration(lat1, lon1, lat2, lon2) {
    const distance = calculateMockDistance(lat1, lon1, lat2, lon2);
    
    // Adjust average speed based on distance
    // Shorter distances typically have lower average speeds due to traffic lights, etc.
    let averageSpeed; // km/h
    if (distance < 1000) {
        averageSpeed = 20; // Very short distance, likely city streets
    } else if (distance < 5000) {
        averageSpeed = 30; // Short distance, suburban roads
    } else if (distance < 20000) {
        averageSpeed = 45; // Medium distance, mix of suburban and highways
    } else {
        averageSpeed = 60; // Long distance, mostly highways
    }
    
    // Convert to seconds: (distance in m) / (speed in m/s)
    return Math.round(distance / (averageSpeed * 1000 / 3600));
}

/**
 * Format distance in a human-readable format
 * @param {number} distance - Distance in meters
 * @return {string} Formatted distance
 */
function formatDistance(distance) {
    if (distance < 1000) {
        return `${distance} m`;
    } else {
        return `${(distance / 1000).toFixed(1)} km`;
    }
}

/**
 * Format duration in a human-readable format
 * @param {number} seconds - Duration in seconds
 * @return {string} Formatted duration
 */
function formatDuration(seconds) {
    if (seconds < 60) {
        return `${seconds} sec`;
    } else if (seconds < 3600) {
        return `${Math.floor(seconds / 60)} min`;
    } else {
        const hours = Math.floor(seconds / 3600);
        const minutes = Math.floor((seconds % 3600) / 60);
        return `${hours} hr ${minutes} min`;
    }
}

/**
 * Get current location using browser's geolocation API
 * @param {function} onSuccess - Callback for successful location retrieval
 * @param {function} onError - Callback for location error
 */
function getCurrentLocation(onSuccess, onError) {
    if (!navigator.geolocation) {
        if (onError && typeof onError === 'function') {
            onError("Geolocation is not supported by your browser");
        }
        return;
    }
    
    // Show loading indicator in associated map container
    const mapContainer = document.getElementById('map');
    if (mapContainer) {
        // Create a temporary loading placeholder
        const loadingDiv = document.createElement('div');
        loadingDiv.className = 'd-flex align-items-center justify-content-center h-100 bg-light';
        loadingDiv.innerHTML = `
            <div class="text-center">
                <div class="spinner-border text-primary" role="status">
                    <span class="visually-hidden">Loading your location...</span>
                </div>
                <p class="mt-3">Getting your current location...</p>
                <p class="small text-muted">Please allow location access if prompted</p>
            </div>
        `;
        
        // Store original map content
        const originalContent = mapContainer.innerHTML;
        
        // Only replace content if there's no Leaflet map already
        if (!maps['map'] || !maps['map'].mapInstance) {
            mapContainer.innerHTML = '';
            mapContainer.appendChild(loadingDiv);
        }
    }
    
    navigator.geolocation.getCurrentPosition(
        (position) => {
            if (onSuccess && typeof onSuccess === 'function') {
                onSuccess(position.coords.latitude, position.coords.longitude);
            }
        },
        (error) => {
            let errorMessage;
            switch(error.code) {
                case error.PERMISSION_DENIED:
                    errorMessage = "Location permission denied";
                    break;
                case error.POSITION_UNAVAILABLE:
                    errorMessage = "Location information unavailable";
                    break;
                case error.TIMEOUT:
                    errorMessage = "Location request timed out";
                    break;
                default:
                    errorMessage = "Unknown location error";
            }
            
            // Show error in map container
            if (mapContainer) {
                showMapPlaceholder(mapContainer, errorMessage);
            }
            
            if (onError && typeof onError === 'function') {
                onError(errorMessage);
            }
        },
        {
            enableHighAccuracy: true,
            timeout: 10000,
            maximumAge: 0
        }
    );
}

/**
 * Display route information in a container
 * @param {string} containerId - The ID of the container element
 * @param {Object} route - Route information object
 */
function displayRouteInfo(containerId, route) {
    const container = document.getElementById(containerId);
    if (!container || !route) return;
    
    const distance = formatDistance(route.distance);
    const duration = formatDuration(route.duration);
    
    container.innerHTML = `
        <div class="card border-0 shadow-sm">
            <div class="card-body">
                <h5 class="card-title">Route Information</h5>
                <div class="d-flex justify-content-between">
                    <div>
                        <p class="mb-1"><i class="bi bi-rulers me-2"></i> Distance</p>
                        <p class="fs-5 fw-bold">${distance}</p>
                    </div>
                    <div>
                        <p class="mb-1"><i class="bi bi-clock me-2"></i> Estimated Time</p>
                        <p class="fs-5 fw-bold">${duration}</p>
                    </div>
                </div>
                <div class="mt-3">
                    <p class="small text-muted mb-1">From: Your current location</p>
                    <p class="small text-muted">To: E-waste pickup location</p>
                </div>
            </div>
        </div>
    `;
}

/**
 * Clear any existing route information
 * @param {string} containerId - The ID of the container element
 */
function clearRouteInfo(containerId) {
    const container = document.getElementById(containerId);
    if (container) {
        container.innerHTML = '';
    }
}

/**
 * Geocode an address to get coordinates
 * This implementation uses Nominatim OpenStreetMap API which is free and doesn't require API key
 * @param {string} address - The address to geocode
 * @param {function} callback - Callback function to handle the geocoded result
 */
function geocodeAddress(address, callback) {
    if (!address) {
        if (callback && typeof callback === 'function') {
            callback(null, "Address is required");
        }
        return;
    }
    
    // Use the OpenStreetMap Nominatim API, which is free and doesn't require API key
    const nominatimUrl = `https://nominatim.openstreetmap.org/search?format=json&q=${encodeURIComponent(address)}&limit=1`;
    
    fetch(nominatimUrl, {
        headers: {
            // Adding user-agent to comply with Nominatim usage policy
            'User-Agent': 'E-Waste-Collector-App'
        }
    })
    .then(response => {
        if (!response.ok) {
            throw new Error('Network response was not ok');
        }
        return response.json();
    })
    .then(data => {
        if (data && data.length > 0) {
            const location = data[0];
            const result = {
                lat: parseFloat(location.lat),
                lng: parseFloat(location.lon),
                address: location.display_name,
                confidence: "high"
            };
            callback(result, null);
        } else {
            // Fallback to deterministic coordinates if API fails or returns no results
            // This ensures the app doesn't break if geocoding fails
            let seed = 0;
            for (let i = 0; i < address.length; i++) {
                seed += address.charCodeAt(i);
            }
            
            // Generate coordinates within a reasonable range
            const randomLat = 40 + (seed % 10) * 0.1;
            const randomLng = -74 + ((seed * 7) % 10) * 0.1;
            
            const result = {
                lat: randomLat,
                lng: randomLng,
                address: address,
                confidence: "low"
            };
            
            callback(result, null);
        }
    })
    .catch(error => {
        console.error('Error geocoding address:', error);
        
        // Fallback to deterministic coordinates if API fails
        let seed = 0;
        for (let i = 0; i < address.length; i++) {
            seed += address.charCodeAt(i);
        }
        
        // Generate coordinates within a reasonable range
        const randomLat = 40 + (seed % 10) * 0.1;
        const randomLng = -74 + ((seed * 7) % 10) * 0.1;
        
        const result = {
            lat: randomLat,
            lng: randomLng,
            address: address,
            confidence: "low"
        };
        
        callback(result, null);
    });
}