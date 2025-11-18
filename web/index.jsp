<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="description" content="Connect with certified e-waste recyclers for safe and responsible disposal of electronic waste">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.5/font/bootstrap-icons.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet">

    <style>
        body {
            font-family: 'Poppins', sans-serif;
            scroll-behavior: smooth;
        }

        .hero {
            background: linear-gradient(rgba(0, 0, 0, 0.7), rgba(0, 0, 0, 0.7)),
                        url('https://images.unsplash.com/photo-1532996122724-e3c354a0b15b?auto=format&fit=crop&w=1920&q=80');
            background-size: cover;
            background-position: center;
            padding: 100px 0;
            color: white;
        }

        .hero-content {
            max-width: 800px;
            margin: 0 auto;
        }

        .feature-icon {
            font-size: 3rem;
            margin-bottom: 1.5rem;
            color: #2ecc71;
            background: rgba(46, 204, 113, 0.1);
            width: 80px;
            height: 80px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .feature-card {
            transition: all 0.3s ease;
            border: none;
            border-radius: 12px;
            box-shadow: 0 5px 15px rgba(0, 0, 0, 0.05);
            overflow: hidden;
        }

        .feature-card:hover {
            transform: translateY(-10px);
            box-shadow: 0 15px 30px rgba(0, 0, 0, 0.1);
        }

        .stat-card {
            border-left: 5px solid #2ecc71;
            border-radius: 8px;
            box-shadow: 0 5px 15px rgba(0, 0, 0, 0.05);
        }

        .btn-success {
            background-color: #2ecc71;
            border-color: #2ecc71;
        }

        .btn-success:hover {
            background-color: #27ae60;
            border-color: #27ae60;
        }

        .btn-outline-light:hover {
            background-color: rgba(255, 255, 255, 0.1);
        }

        .section-title {
            position: relative;
            padding-bottom: 15px;
            margin-bottom: 30px;
        }

        .section-title:after {
            content: '';
            position: absolute;
            bottom: 0;
            left: 50%;
            transform: translateX(-50%);
            width: 80px;
            height: 3px;
            background-color: #2ecc71;
        }

        .navbar {
            transition: all 0.3s ease;
        }

        .navbar.scrolled {
            background-color: rgba(33, 37, 41, 0.95) !important;
            box-shadow: 0 2px 10px rgba(0, 0, 0, 0.1);
        }

        .navbar-brand {
            font-weight: 700;
            display: flex;
            align-items: center;
        }

        .navbar-brand i {
            font-size: 1.5em;
            margin-right: 8px;
            color: #2ecc71;
        }

        .process-steps {
            position: relative;
        }

        .process-steps::before {
            content: '';
            position: absolute;
            top: 30px;
            left: 0;
            width: 100%;
            height: 2px;
            background-color: #e9ecef;
            z-index: -1;
        }

        .step-number {
            width: 60px;
            height: 60px;
            background-color: #2ecc71;
            color: white;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            font-weight: bold;
            margin: 0 auto 1.5rem;
        }

        .testimonial-card {
            border: none;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 5px 15px rgba(0, 0, 0, 0.05);
        }

        .testimonial-quote {
            font-size: 1.2rem;
            font-style: italic;
            position: relative;
            padding: 0 20px;
        }

        .testimonial-quote::before {
            content: '\201C';
            font-size: 3rem;
            position: absolute;
            left: -10px;
            top: -20px;
            color: #2ecc71;
            opacity: 0.3;
        }

        .impact-counter {
            font-size: 2.5rem;
            font-weight: 700;
            color: #2ecc71;
        }

        .cta-section {
            background: linear-gradient(rgba(0, 0, 0, 0.7), rgba(0, 0, 0, 0.7)),
                        url('https://images.unsplash.com/photo-1532996122724-e3c354a0b15b?auto=format&fit=crop&w=1920&q=80');
            background-size: cover;
            background-position: center;
            padding: 80px 0;
            color: white;
        }

        .footer-link {
            transition: all 0.2s ease;
        }

        .footer-link:hover {
            color: #2ecc71 !important;
            transform: translateX(5px);
        }

        .social-icon {
            transition: all 0.3s ease;
            display: inline-flex;
            width: 40px;
            height: 40px;
            background-color: rgba(255, 255, 255, 0.1);
            border-radius: 50%;
            align-items: center;
            justify-content: center;
            margin-right: 10px;
        }

        .social-icon:hover {
            background-color: #2ecc71;
            transform: translateY(-3px);
        }

        @media (max-width: 768px) {
            .hero {
                padding: 80px 0;
            }
            
            .process-steps::before {
                display: none;
            }
            
            .step-number {
                margin-bottom: 1rem;
            }
        }
    </style>
</head>
<body>
<!-- Navigation -->
<nav class="navbar navbar-expand-lg navbar-dark bg-dark">
    <div class="container">
        <a class="navbar-brand" href="#">E-Waste Collector</a>
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
            <span class="navbar-toggler-icon"></span>
        </button>
        <div class="collapse navbar-collapse" id="navbarNav">
            <ul class="navbar-nav ms-auto">
                <li class="nav-item">
                    <a class="nav-link" href="#how-it-works">How It Works</a>
                </li>
                <li class="nav-item">
                    <a class="nav-link" href="#benefits">Benefits</a>
                </li>
                <li class="nav-item">
                    <a class="btn btn-success ms-2" href="login.jsp">Login</a>
                </li>
                <li class="nav-item">
                    <a class="btn btn-outline-light ms-2" href="register.jsp">Sign Up</a>
                </li>
            </ul>
        </div>
    </div>
</nav>

<!-- Hero Section -->
<section class="hero">
    <div class="container text-center">
        <h1 class="display-4 mb-4">A Smarter Way to Dispose E-Waste</h1>
        <p class="lead mb-5">Connect with recyclers and dispose of your electronic waste responsibly.</p>
        <div class="d-flex justify-content-center gap-3">
            <a href="register.jsp?role=GIVER" class="btn btn-success btn-lg">I Want to Dispose E-Waste</a>
            <a href="register.jsp?role=RECYCLER" class="btn btn-outline-light btn-lg">I’m a Recycler</a>
        </div>
    </div>
</section>

<!-- How It Works Section -->
<section id="how-it-works" class="py-5">
    <div class="container">
        <h2 class="text-center mb-5">How It Works</h2>
        <div class="row g-4">
            <div class="col-md-4">
                <div class="card h-100 feature-card">
                    <div class="card-body text-center">
                        <i class="bi bi-person-plus feature-icon"></i>
                        <h4>Register</h4>
                        <p>Sign up as an E-Waste Giver or Recycler. We maintain separate accounts and dashboards for each.</p>
                    </div>
                </div>
            </div>
            <div class="col-md-4">
                <div class="card h-100 feature-card">
                    <div class="card-body text-center">
                        <i class="bi bi-calendar-check feature-icon"></i>
                        <h4>Schedule Pickup</h4>
                        <p>E-Waste Givers can submit pickup requests with preferred dates and e-waste details.</p>
                    </div>
                </div>
            </div>
            <div class="col-md-4">
                <div class="card h-100 feature-card">
                    <div class="card-body text-center">
                        <i class="bi bi-recycle feature-icon"></i>
                        <h4>Recycle Responsibly</h4>
                        <p>Recyclers accept requests and ensure safe pickup, disposal, and recycling of electronics.</p>
                    </div>
                </div>
            </div>
        </div>
    </div>
</section>

<!-- Benefits Section -->
<section id="benefits" class="py-5 bg-light">
    <div class="container">
        <h2 class="text-center mb-5">Why Choose Us?</h2>
        <div class="row">
            <div class="col-md-3 mb-4">
                <div class="card stat-card h-100">
                    <div class="card-body">
                        <h3 class="text-success"> Platform to Connect</h3>
                        <p class="mb-0">Connect with Recyclers</p>
                    </div>
                </div>
            </div>
            <div class="col-md-3 mb-4">
                <div class="card stat-card h-100">
                    <div class="card-body">
                        <h3 class="text-success">Pickup Tracking</h3>
                        <p class="mb-0">Regular Pickup Updates</p>
                    </div>
                </div>
            </div>
            <div class="col-md-3 mb-4">
                <div class="card stat-card h-100">
                    <div class="card-body">
                        <h3 class="text-success">Secure</h3>
                        <p class="mb-0">Data Wipe Assurance</p>
                    </div>
                </div>
            </div>
            <div class="col-md-3 mb-4">
                <div class="card stat-card h-100">
                    <div class="card-body">
                        <h3 class="text-success">Eco-Friendly</h3>
                        <p class="mb-0">Disposal of E-Waste</p>
                    </div>
                </div>
            </div>
        </div>
    </div>
</section>

<footer class="bg-dark text-white py-5 mt-auto">
    <div class="container">
        <div class="row">
            <div class="col-lg-4 mb-4 mb-lg-0">
                <h5 class="fw-bold mb-3"><i class="bi bi-recycle me-2"></i>E-Waste Collector</h5>
                <p class="text-light">Bridging the gap between e-waste generators and certified recyclers. Making electronic waste disposal easy, secure, and environmentally friendly.</p>
               <div class="d-flex gap-3 fs-5">
    <a href="https://facebook.com" class="text-decoration-none text-light" target="_blank">
        <i class="bi bi-facebook"></i>
    </a>
    <a href="https://twitter.com" class="text-decoration-none text-light" target="_blank">
        <i class="bi bi-twitter"></i>
    </a>
    <a href="https://instagram.com" class="text-decoration-none text-light" target="_blank">
        <i class="bi bi-instagram"></i>
    </a>
    <a href="https://linkedin.com" class="text-decoration-none text-light" target="_blank">
        <i class="bi bi-linkedin"></i>
    </a>
</div>

            </div>
            <div class="col-lg-2 col-md-4 mb-4 mb-md-0">
                <h5 class="fw-bold mb-3">Quick Links</h5>
                <ul class="list-unstyled">
                    <li class="mb-2"><a href="#how-it-works" class="text-light text-decoration-none footer-link">How It Works</a></li>
                    <li class="mb-2"><a href="#benefits" class="text-light text-decoration-none footer-link">Benefits</a></li>
                    <li class="mb-2"><a href="#impact" class="text-light text-decoration-none footer-link">Our Impact</a></li>
                    <li><a href="#testimonials" class="text-light text-decoration-none footer-link">Testimonials</a></li>
                </ul>
            </div>
            <div class="col-lg-2 col-md-4 mb-4 mb-md-0">
                <h5 class="fw-bold mb-3">For Users</h5>
                <ul class="list-unstyled">
                    <li class="mb-2"><a href="login.jsp" class="text-light text-decoration-none footer-link">Login</a></li>
                    <li class="mb-2"><a href="register.jsp" class="text-light text-decoration-none footer-link">Sign Up</a></li>
                    <li class="mb-2"><a href="#" class="text-light text-decoration-none footer-link">FAQs</a></li>
                    <li><a href="#" class="text-light text-decoration-none footer-link">Privacy Policy</a></li>
                </ul>
            </div>
            <div class="col-lg-4 col-md-4">
                <h5 class="fw-bold mb-3">Contact Us</h5>
                <ul class="list-unstyled">
                    <li class="mb-2"><i class="bi bi-envelope me-2"></i> support@ewastecollector.com</li>
                    <li class="mb-2"><i class="bi bi-telephone me-2"></i> +91 9876543210</li>
                    <li><i class="bi bi-geo-alt me-2"></i> Navi Mumbai, India</li>
                </ul>
                
            </div>
        </div>
        <hr class="my-4 border-secondary">
        <div class="text-center text-light">
            <small>&copy; <%= new java.text.SimpleDateFormat("yyyy").format(new java.util.Date()) %> E-Waste Collector. All rights reserved.</small>
        </div>
    </div>
</footer>
</body>
</html>