<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Register - FoodieExpress</title>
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
                            <i class="fas fa-user-plus" style="font-size:4rem;margin-bottom:1rem;opacity:0.5;"></i>
                            <h2>Join FoodieExpress!</h2>
                            <p>Create your account and start ordering from the best restaurants in town.</p>
                            <div class="mt-4">
                                <div class="d-flex justify-content-center gap-4">
                                    <div><i class="fas fa-gift" style="color:var(--accent)"></i> Welcome Offers</div>
                                    <div><i class="fas fa-percent" style="color:var(--accent)"></i> Daily Discounts</div>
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
                        <h3 style="font-weight:700;margin-bottom:0.5rem;">Create Account</h3>
                        <p style="color:var(--gray-600);margin-bottom:1.5rem;">Join thousands of food lovers</p>

                        <% if (request.getAttribute("error") != null) { %>
                            <div class="alert alert-danger"><i class="fas fa-exclamation-circle"></i> <%= request.getAttribute("error") %></div>
                        <% } %>
                        <% if (request.getAttribute("success") != null) { %>
                            <div class="alert alert-success"><i class="fas fa-check-circle"></i> <%= request.getAttribute("success") %></div>
                        <% } %>

                        <form action="auth/register" method="post">
                            <div class="row">
                                <div class="col-md-6 form-group">
                                    <label class="form-label">Full Name *</label>
                                    <input type="text" name="name" class="form-control" placeholder="Your name" required>
                                </div>
                                <div class="col-md-6 form-group">
                                    <label class="form-label">Email *</label>
                                    <input type="email" name="email" class="form-control" placeholder="Your email" required>
                                </div>
                            </div>
                            <div class="row">
                                <div class="col-md-6 form-group">
                                    <label class="form-label">Password *</label>
                                    <input type="password" name="password" class="form-control" placeholder="Create password" required>
                                </div>
                                <div class="col-md-6 form-group">
                                    <label class="form-label">Phone</label>
                                    <input type="text" name="phone" class="form-control" placeholder="Phone number">
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="form-label">Delivery Address</label>
                                <textarea name="address" class="form-control" placeholder="Your address" rows="2"></textarea>
                            </div>
                            <div class="form-group">
                                <label class="form-label">I want to join as</label>
                                <select name="role" class="form-control">
                                    <option value="customer">Customer (Order Food)</option>
                                    <option value="restaurant">Restaurant Partner</option>
                                    <option value="delivery">Delivery Agent</option>
                                </select>
                            </div>
                            <button type="submit" class="btn btn-primary btn-block btn-lg"><i class="fas fa-user-plus"></i> Create Account</button>
                        </form>
                        <div class="text-center mt-3">
                            <small style="color:var(--gray-600);">Already have an account? <a href="login.jsp" style="color:var(--primary);font-weight:600;">Login here</a></small>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/js/bootstrap.bundle.min.js"></script>
</body>
</html>
