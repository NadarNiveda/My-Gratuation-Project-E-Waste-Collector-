<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Register - E-Waste Collector</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    <link rel="stylesheet" href="css/style.css">
</head>
<body class="bg-light">
    <div class="container">
        <div class="row justify-content-center my-5">
            <div class="col-md-8">
                <!-- Logo and App Name -->
                <div class="text-center mb-4">
                    <i class="bi bi-recycle text-success" style="font-size: 3rem;"></i>
                    <h1 class="h3 mt-2">E-Waste Collector</h1>
                    <p class="text-muted">A Smarter Way to Dispose E-Waste</p>
                </div>
                
                <!-- Registration Card -->
                <div class="card shadow-sm">
                    <div class="card-body p-4 p-md-5">
                        <h2 class="card-title text-center mb-4">Create an Account</h2>
                        
                        <!-- Error Message -->
                        <% if (request.getAttribute("error") != null) { %>
                            <div class="alert alert-danger">
                                <%= request.getAttribute("error") %>
                            </div>
                        <% } %>
                        
                        <form action="register" method="post">
                            <div class="row mb-3">
                                <div class="col-md-6 mb-3 mb-md-0">
                                    <label for="name" class="form-label">Full Name</label>
                                    <div class="input-group">
                                        <span class="input-group-text"><i class="bi bi-person"></i></span>
                                        <input type="text" class="form-control" id="name" name="name" placeholder="Enter your full name" required>
                                    </div>
                                </div>
                                <div class="col-md-6">
                                    <label for="email" class="form-label">Email Address</label>
                                    <div class="input-group">
                                        <span class="input-group-text"><i class="bi bi-envelope"></i></span>
                                        <input type="email" class="form-control" id="email" name="email" placeholder="Enter your email" required>
                                    </div>
                                </div>
                            </div>
                            
                            <div class="row mb-3">
                                <div class="col-md-6 mb-3 mb-md-0">
                                    <label for="password" class="form-label">Password</label>
                                    <div class="input-group">
                                        <span class="input-group-text"><i class="bi bi-lock"></i></span>
                                        <input type="password" class="form-control" id="password" name="password" placeholder="Create a password" required>
                                    </div>
                                    <div class="form-text">Password must be at least 8 characters</div>
                                </div>
                                <div class="col-md-6">
                                    <label for="confirmPassword" class="form-label">Confirm Password</label>
                                    <div class="input-group">
                                        <span class="input-group-text"><i class="bi bi-lock-fill"></i></span>
                                        <input type="password" class="form-control" id="confirmPassword" name="confirmPassword" placeholder="Confirm your password" required>
                                    </div>
                                </div>
                            </div>
                            
                            <div class="row mb-3">
                                <div class="col-md-6 mb-3 mb-md-0">
                                    <label for="phone" class="form-label">Phone Number</label>
                                    <div class="input-group">
                                        <span class="input-group-text"><i class="bi bi-telephone"></i></span>
                                        <input type="tel" class="form-control" id="phone" name="phone" placeholder="Enter your phone number" required>
                                    </div>
                                </div>
                                <div class="col-md-6">
                                    <label for="role" class="form-label">Register as</label>
                                    <select class="form-select" id="role" name="role" required onchange="toggleServiceArea()">
                                        <option value="" selected disabled>Select your role</option>
                                        <option value="GIVER">E-Waste Giver</option>
                                        <option value="RECYCLER">E-Waste Recycler</option>
                                    </select>
                                </div>
                            </div>
                            
                            <div class="mb-3">
                                <label for="address" class="form-label">Address</label>
                                <textarea class="form-control" id="address" name="address" rows="2" placeholder="Enter your complete address" required></textarea>
                            </div>
                            
                            <div id="serviceAreaSection" class="mb-4" style="display: none;">
                                <label for="serviceArea" class="form-label">Service Area</label>
                                <textarea class="form-control" id="serviceArea" name="serviceArea" rows="2" placeholder="Describe the areas where you provide recycling services"></textarea>
                                <div class="form-text">Example: Mumbai Western Suburbs, Thane, Navi Mumbai</div>
                            </div>
                            
                            <div class="d-grid">
                                <button type="submit" class="btn btn-success btn-lg">Register</button>
                            </div>
                        </form>
                        
                        <div class="mt-4 text-center">
                            <p>Already have an account? <a href="login.jsp" class="text-success">Login Now</a></p>
                            <a href="index.jsp" class="text-muted"><i class="bi bi-house-door"></i> Back to Home</a>
                        </div>
                    </div>
                </div>
                
                <!-- Footer Note -->
                <div class="text-center mt-4">
                    <p class="text-muted small">&copy; 2023 E-Waste Collector. All rights reserved.</p>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        function toggleServiceArea() {
            const role = document.getElementById('role').value;
            const serviceAreaSection = document.getElementById('serviceAreaSection');
            
            if (role === 'RECYCLER') {
                serviceAreaSection.style.display = 'block';
                document.getElementById('serviceArea').setAttribute('required', '');
            } else {
                serviceAreaSection.style.display = 'none';
                document.getElementById('serviceArea').removeAttribute('required');
            }
        }
    </script>
    <script src="js/main.js"></script>
</body>
</html>
