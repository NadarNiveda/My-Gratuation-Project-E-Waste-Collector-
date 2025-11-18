/**
 * E-Waste Collector - Main JavaScript File
 * Contains utility functions and event handlers for the application
 */

// Wait for the DOM to be fully loaded
document.addEventListener('DOMContentLoaded', function() {
    // Initialize tooltips
    initTooltips();
    
    // Initialize notifications
    initNotifications();
    
    // Add confirm dialogs to critical actions
    initConfirmDialogs();
    
    // Set current date in date inputs
    setMinimumDates();
    
    // Show success messages with auto-dismiss
    autoDismissAlerts();
});

/**
 * Initialize Bootstrap tooltips
 */
function initTooltips() {
    // Initialize all tooltips
    var tooltipTriggerList = [].slice.call(document.querySelectorAll('[data-bs-toggle="tooltip"]'));
    tooltipTriggerList.map(function(tooltipTriggerEl) {
        return new bootstrap.Tooltip(tooltipTriggerEl);
    });
}

/**
 * Mark notifications as read when clicked
 */
function initNotifications() {
    // Get all notification links
    var notificationLinks = document.querySelectorAll('.dropdown-menu .dropdown-item');
    
    // Add click event to mark notification as read
    notificationLinks.forEach(function(link) {
        link.addEventListener('click', function(e) {
            // In a real implementation, this would make an AJAX call to mark the notification as read
            // For now, just remove the bold styling
            this.classList.remove('fw-bold');
            
            // Update notification count
            var badge = document.querySelector('#navbarDropdownNotifications .badge');
            if (badge) {
                var count = parseInt(badge.textContent) - 1;
                if (count <= 0) {
                    badge.style.display = 'none';
                } else {
                    badge.textContent = count;
                }
            }
        });
    });
}

/**
 * Add confirmation dialogs to critical actions
 */
function initConfirmDialogs() {
    // Get all elements with data-confirm attribute
    var confirmElements = document.querySelectorAll('[data-confirm]');
    
    // Add confirmation dialog
    confirmElements.forEach(function(element) {
        element.addEventListener('click', function(e) {
            var message = this.getAttribute('data-confirm') || 'Are you sure you want to proceed?';
            if (!confirm(message)) {
                e.preventDefault();
            }
        });
    });
}

/**
 * Set minimum dates for date inputs (to prevent scheduling in the past)
 */
function setMinimumDates() {
    // Find pickup date inputs
    var dateInputs = document.querySelectorAll('input[type="datetime-local"]');
    
    if (dateInputs.length > 0) {
        // Get tomorrow's date
        var tomorrow = new Date();
        tomorrow.setDate(tomorrow.getDate() + 1);
        tomorrow.setHours(9, 0, 0, 0);
        
        // Format date for input
        var formattedDate = tomorrow.toISOString().slice(0, 16);
        
        // Set minimum date
        dateInputs.forEach(function(input) {
            input.min = formattedDate;
        });
    }
}

/**
 * Auto-dismiss alert messages after 5 seconds
 */
function autoDismissAlerts() {
    // Get all dismissible alerts
    var alerts = document.querySelectorAll('.alert-dismissible');
    
    // Set timeout to dismiss after 5 seconds
    alerts.forEach(function(alert) {
        setTimeout(function() {
            var bsAlert = new bootstrap.Alert(alert);
            bsAlert.close();
        }, 5000);
    });
}

/**
 * Format a date object to a readable string
 * @param {Date} date - The date to format
 * @return {string} Formatted date string
 */
function formatDate(date) {
    if (!date) return '';
    
    const options = { 
        year: 'numeric', 
        month: 'short', 
        day: 'numeric',
        hour: '2-digit',
        minute: '2-digit'
    };
    
    return new Date(date).toLocaleDateString('en-US', options);
}

/**
 * Handle initialization of maps using the maps.js library
 * This function is maintained for backward compatibility
 * and delegates to the initMap function in maps.js
 */
function initializeMap(containerId, lat, lng) {
    // Delegate to the enhanced initMap function
    if (typeof initMap === 'function') {
        initMap(containerId, lat, lng);
    } else {
        console.error('Map initialization function not found. Make sure maps.js is loaded.');
        // Get map container
        const mapContainer = document.getElementById(containerId);
        if (mapContainer) {
            mapContainer.innerHTML = `
                <div class="alert alert-warning">
                    <i class="bi bi-exclamation-triangle"></i> 
                    Map functionality unavailable. Please check that the maps.js file is loaded.
                </div>
            `;
        }
    }
}

/**
 * Get current location using browser's geolocation API
 * This function is maintained for backward compatibility
 * and delegates to the getCurrentLocation function in maps.js
 * @param {function} callback - Callback function to handle coordinates
 */
function getCurrentLocation(callback) {
    // Delegate to the enhanced getCurrentLocation function
    if (typeof window.getCurrentLocation === 'function') {
        window.getCurrentLocation(callback, function(error) {
            alert('Error getting your location: ' + error);
        });
    } else {
        alert('Location functionality unavailable. Please check that the maps.js file is loaded.');
        console.error('Location function not found. Make sure maps.js is loaded.');
    }
}

/**
 * Utility function to validate form inputs
 * @param {HTMLFormElement} form - The form to validate
 * @return {boolean} True if form is valid, false otherwise
 */
function validateForm(form) {
    // Check if the form exists and has the checkValidity method
    if (!form || typeof form.checkValidity !== 'function') {
        console.error('Invalid form element');
        return false;
    }
    
    // Add was-validated class to show validation feedback
    form.classList.add('was-validated');
    
    // Return form validity
    return form.checkValidity();
}
