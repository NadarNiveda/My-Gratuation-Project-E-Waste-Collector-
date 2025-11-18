<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>User Profile - E-Waste Collector</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.8.1/font/bootstrap-icons.css" rel="stylesheet">
    <link href="css/style.css" rel="stylesheet">
</head>
<body>
    <%@ include file="/common/header.jsp" %>
    
    <div class="container py-5">
        <div class="row">
            <div class="col-lg-4">
                <div class="card mb-4">
                    <div class="card-body text-center">
                        <img src="https://ui-avatars.com/api/?name=${sessionScope.name}&background=2c3e50&color=fff&size=128" 
                             alt="avatar" class="rounded-circle img-fluid mb-3" style="width: 150px;">
                        <h5 class="mb-1">${sessionScope.name}</h5>
                        <p class="text-muted mb-1">${sessionScope.role}</p>
                        <p class="text-muted mb-4">
                            <i class="bi bi-geo-alt-fill me-1"></i>${userAddress}
                        </p>
                    </div>
                </div>
            </div>
            
            <div class="col-lg-8">
                <div class="card mb-4">
                    <div class="card-header">
                        <h5 class="mb-0">Profile Details</h5>
                    </div>
                    <div class="card-body">
                        <% if(request.getAttribute("success") != null) { %>
                            <div class="alert alert-success alert-dismissible fade show" role="alert">
                                <%= request.getAttribute("success") %>
                                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                            </div>
                        <% } %>
                        
                        <% if(request.getAttribute("error") != null) { %>
                            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                                <%= request.getAttribute("error") %>
                                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                            </div>
                        <% } %>
                        
                        <form action="profile" method="post">
                            <div class="mb-3 row">
                                <label for="email" class="col-sm-3 col-form-label">Email</label>
                                <div class="col-sm-9">
                                    <input type="email" class="form-control-plaintext" id="email" name="email" 
                                           value="${userEmail}" readonly>
                                </div>
                            </div>
                            
                            <div class="mb-3 row">
                                <label for="name" class="col-sm-3 col-form-label">Full Name</label>
                                <div class="col-sm-9">
                                    <input type="text" class="form-control" id="name" name="name" 
                                           value="${userName}" required>
                                </div>
                            </div>
                            
                            <div class="mb-3 row">
                                <label for="phone" class="col-sm-3 col-form-label">Phone Number</label>
                                <div class="col-sm-9">
                                    <input type="tel" class="form-control" id="phone" name="phone" 
                                           value="${userPhone}" required>
                                </div>
                            </div>
                            
                            <div class="mb-3 row">
                                <label for="address" class="col-sm-3 col-form-label">Address</label>
                                <div class="col-sm-9">
                                    <textarea class="form-control" id="address" name="address" 
                                              rows="3" required>${userAddress}</textarea>
                                </div>
                            </div>
                            
                            <% if(session.getAttribute("role") != null && session.getAttribute("role").equals("RECYCLER")) { %>
                                <div class="mb-3 row">
                                    <label for="serviceArea" class="col-sm-3 col-form-label">Service Area</label>
                                    <div class="col-sm-9">
                                        <textarea class="form-control" id="serviceArea" name="serviceArea" 
                                                  rows="2">${serviceArea}</textarea>
                                        <div class="form-text">List the areas where you provide e-waste collection services</div>
                                    </div>
                                </div>
                            <% } %>
                            
                            <hr class="my-4">
                            
                            <h5 class="mb-3">Change Password (Optional)</h5>
                            
                            <div class="mb-3 row">
                                <label for="currentPassword" class="col-sm-3 col-form-label">Current Password</label>
                                <div class="col-sm-9">
                                    <input type="password" class="form-control" id="currentPassword" name="currentPassword">
                                </div>
                            </div>
                            
                            <div class="mb-3 row">
                                <label for="newPassword" class="col-sm-3 col-form-label">New Password</label>
                                <div class="col-sm-9">
                                    <input type="password" class="form-control" id="newPassword" name="newPassword">
                                </div>
                            </div>
                            
                            <div class="mb-3 row">
                                <label for="confirmPassword" class="col-sm-3 col-form-label">Confirm New Password</label>
                                <div class="col-sm-9">
                                    <input type="password" class="form-control" id="confirmPassword" name="confirmPassword">
                                </div>
                            </div>
                            
                            <div class="text-center">
                                <button type="submit" class="btn btn-primary">
                                    <i class="bi bi-save me-1"></i> Save Changes
                                </button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <script src="js/main.js"></script>
</body>
</html>