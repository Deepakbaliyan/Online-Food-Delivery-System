<%@ page import="com.food.model.User" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login - FoodieExpress</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="css/style.css">
</head>
<body class="auth-page">
    <div class="container">
        <div class="row justify-content-center">
            <div class="col-lg-10">
                <div class="auth-card row g-0">
                    <div class="col-lg-6 auth-image">
                        <div>
                            <i class="fas fa-utensils" style="font-size:4rem;margin-bottom:1rem;opacity:0.5;"></i>
                            <h2>Welcome Back!</h2>
                            <p>Log in to continue your food journey. Fresh meals are just a click away!</p>
                            <div class="mt-4">
                                <div class="d-flex justify-content-center gap-4">
                                    <div><i class="fas fa-check-circle" style="color:var(--success)"></i> 50+ Restaurants</div>
                                    <div><i class="fas fa-check-circle" style="color:var(--success)"></i> Fast Delivery</div>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="col-lg-6 auth-form">
                        <div class="mb-4">
                            <a href="index.jsp" class="text-decoration-none" style="color:var(--primary);font-weight:600;">
                                <i class="fas fa-arrow-left"></i> Back to Home
                            </a>
                        </div>
                        <h3 style="font-weight:700;margin-bottom:0.5rem;">Log In</h3>
                        <p style="color:var(--gray-600);margin-bottom:1.5rem;">Access your account to order food</p>

                        <% if (request.getAttribute("error") != null) { %>
                            <div class="alert alert-danger"><i class="fas fa-exclamation-circle"></i> <%= request.getAttribute("error") %></div>
                        <% } %>
                        <% if (request.getAttribute("success") != null) { %>
                            <div class="alert alert-success"><i class="fas fa-check-circle"></i> <%= request.getAttribute("success") %></div>
                        <% } %>
                        <% if (request.getParameter("registered") != null) { %>
                            <div class="alert alert-success"><i class="fas fa-check-circle"></i> Registration successful! Please login.</div>
                        <% } %>

                        <form action="auth/login" method="post">
                            <div class="form-group">
                                <label class="form-label">Email Address</label>
                                <input type="email" name="email" class="form-control" placeholder="Enter your email" required>
                            </div>
                            <div class="form-group">
                                <label class="form-label">Password</label>
                                <input type="password" name="password" class="form-control" placeholder="Enter your password" required>
                            </div>
                            <button type="submit" class="btn btn-primary btn-block btn-lg"><i class="fas fa-sign-in-alt"></i> Login</button>
                        </form>
                        <div class="text-center mt-3">
                            <small style="color:var(--gray-600);">Don't have an account? <a href="register.jsp" style="color:var(--primary);font-weight:600;">Register here</a></small>
                        </div>
                        <div class="mt-4 pt-3 border-top">
                            <small style="color:var(--gray-500);font-size:0.8rem;">Demo Credentials:</small>
                            <div class="row g-1 mt-1" style="font-size:0.75rem;color:var(--gray-600);">
                                <div class="col-6"><strong>Admin:</strong> admin@foodie.com / admin123</div>
                                <div class="col-6"><strong>Restaurant:</strong> pizza@foodie.com / pass123</div>
                                <div class="col-6"><strong>Customer:</strong> rahul@email.com / user123</div>
                                <div class="col-6"><strong>Delivery:</strong> rajesh.d@foodie.com / del123</div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/js/bootstrap.bundle.min.js"></script>
</body>
</html>
