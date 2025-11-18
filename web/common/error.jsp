<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page isErrorPage="true" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Error - E-Waste Collector</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body class="bg-light">
    <!-- Container -->
    <div class="container py-5">
        <div class="row justify-content-center">
            <div class="col-md-8 col-lg-6">
                <!-- Error Card -->
                <div class="card border-0 shadow-sm text-center py-5">
                    <div class="card-body">
                        <i class="bi bi-exclamation-triangle-fill text-danger" style="font-size: 4rem;"></i>
                        <h1 class="mt-4 mb-3">Oops! Something went wrong</h1>
                        
                        <% if (request.getAttribute("error") != null) { %>
                            <div class="alert alert-danger mx-auto" style="max-width: 80%;">
                                <%= request.getAttribute("error") %>
                            </div>
                        <% } else if (exception != null) { %>
                            <div class="alert alert-danger mx-auto" style="max-width: 80%;">
                                <%= exception.getMessage() %>
                            </div>
                        <% } else { %>
                            <p class="text-muted">An unexpected error occurred while processing your request.</p>
                        <% } %>
                        
                        <div class="mt-4">
                            <a href="${pageContext.request.contextPath}/index.jsp" class="btn btn-outline-secondary me-2">
                                <i class="bi bi-house-door"></i> Home
                            </a>
                            <button class="btn btn-outline-primary" onclick="history.back()">
                                <i class="bi bi-arrow-left"></i> Go Back
                            </button>
                        </div>
                    </div>
                </div>
                
                <!-- Support Note -->
                <div class="text-center mt-4">
                    <p class="text-muted small">
                        If the problem persists, please contact support at <a href="mailto:support@ewastecollector.com">support@ewastecollector.com</a>
                    </p>
                </div>
            </div>
        </div>
    </div>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>