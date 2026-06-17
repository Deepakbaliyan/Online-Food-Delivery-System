<%@ page import="com.food.dao.*, com.food.model.*, java.util.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>FoodieExpress - Delicious Food Delivered To Your Doorstep</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <%
        User user = (User) session.getAttribute("user");
        RestaurantDAO restDAO = new RestaurantDAO();
        List<Restaurant> topRestaurants = restDAO.getApproved();
        if (topRestaurants.size() > 8) topRestaurants = topRestaurants.subList(0, 8);
        List<String> cuisines = restDAO.getCuisines();
    %>

    <nav class="navbar">
        <div class="container">
            <a class="navbar-brand" href="<%= request.getContextPath() %>/">
                <i class="fas fa-utensils"></i> Foodie<span>Express</span>
            </a>
            <div>
                <% if (user == null) { %>
                    <a href="login.jsp" class="btn btn-outline btn-sm me-2"><i class="fas fa-sign-in-alt"></i> Login</a>
                    <a href="register.jsp" class="btn btn-primary btn-sm"><i class="fas fa-user-plus"></i> Register</a>
                <% } else { %>
                    <a href="<%= user.getRole() %>/dashboard.jsp" class="btn btn-primary btn-sm">
                        <i class="fas fa-tachometer-alt"></i> Dashboard
                    </a>
                    <a href="auth/logout" class="btn btn-outline btn-sm ms-2">
                        <i class="fas fa-sign-out-alt"></i> Logout
                    </a>
                <% } %>
            </div>
        </div>
    </nav>

    <section class="hero-section">
        <div class="container">
            <div class="row align-items-center">
                <div class="col-lg-6 hero-content">
                    <div class="hero-badge"><i class="fas fa-rocket"></i> India's Fastest Food Delivery</div>
                    <h1 class="hero-title">Hungry? We've Got<br><span>Your Back</span></h1>
                    <p class="hero-subtitle">Order from the best restaurants near you and get delicious food delivered hot & fresh to your doorstep in minutes!</p>
                    <form action="<%= request.getContextPath() %>/user/browse.jsp" class="hero-search" method="get">
                        <input type="text" name="search" placeholder="Search for restaurants or cuisines..." required>
                        <button type="submit"><i class="fas fa-search"></i> Search</button>
                    </form>
                    <div class="hero-stats">
                        <div class="hero-stat"><h3>50+</h3><p>Restaurants</p></div>
                        <div class="hero-stat"><h3>500+</h3><p>Menu Items</p></div>
                        <div class="hero-stat"><h3>10K+</h3><p>Happy Customers</p></div>
                    </div>
                </div>
                <div class="col-lg-6 hero-image d-none d-lg-block">
                    <img src="https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=600" alt="Delicious Food" onerror="this.style.display='none'">
                    <div class="floating-card floating-card-1">
                        <div><i class="fas fa-star text-warning"></i> <strong>4.8 ★</strong></div>
                        <small style="color:#666;">1,234 ratings</small>
                    </div>
                    <div class="floating-card floating-card-2">
                        <div><i class="fas fa-motorcycle" style="color:var(--primary)"></i> <strong>30 min</strong></div>
                        <small style="color:#666;">Avg. delivery time</small>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <section class="section">
        <div class="container">
            <div class="section-header">
                <h2 class="section-title">Browse by <span class="text-primary">Cuisine</span></h2>
                <p class="section-subtitle">Explore a world of flavors, from local favorites to global cuisines</p>
            </div>
            <div class="row g-3">
                <% String[] cuisineIcons = {"fa-solid fa-bowl-food","fa-solid fa-wheat-awn","fa-solid fa-pizza-slice","fa-solid fa-burger","fa-solid fa-leaf","fa-solid fa-fish","fa-solid fa-pepper-hot","fa-solid fa-cake-candles","fa-solid fa-carrot","fa-solid fa-seedling"};
                   String[] cuisineColors = {"#FF6B35","#28A745","#E74C3C","#F39C12","#27AE60","#3498DB","#E74C3C","#9B59B6","#2ECC71","#1ABC9C"};
                   int ci = 0;
                   for (String c : cuisines) { String icon = cuisineIcons[ci % cuisineIcons.length]; String color = cuisineColors[ci % cuisineColors.length]; ci++; %>
                <div class="col-6 col-md-3">
                    <a href="<%= request.getContextPath() %>/user/browse.jsp?cuisine=<%= c %>" style="text-decoration:none;">
                        <div class="category-card animate-fade-in-up" style="animation-delay:<%= (ci*0.1) %>s">
                            <div class="category-icon" style="background:linear-gradient(135deg, <%= color %>, <%= color %>dd)"><i class="<%= icon %>"></i></div>
                            <h5><%= c %></h5>
                            <p>Explore dishes</p>
                        </div>
                    </a>
                </div>
                <% } %>
            </div>
        </div>
    </section>

    <section class="section bg-white">
        <div class="container">
            <div class="section-header">
                <h2 class="section-title">Top <span class="text-primary">Restaurants</span></h2>
                <p class="section-subtitle">Hand-picked restaurants with amazing food and quick delivery</p>
            </div>
            <div class="row g-4">
                <% for (Restaurant r : topRestaurants) { %>
                <div class="col-md-6 col-lg-3">
                    <a href="<%= request.getContextPath() %>/user/browse.jsp?restaurantId=<%= r.getId() %>" style="text-decoration:none;color:inherit;">
                        <div class="card restaurant-card h-100">
                            <div style="position:relative;">
                                <div style="height:180px;background:linear-gradient(135deg, <%= r.getRating() >= 4.5 ? "#FF6B35" : "#004E89" %>, <%= r.getRating() >= 4.5 ? "#FFB347" : "#1A6FB5" %>);display:flex;align-items:center;justify-content:center;font-size:3rem;color:rgba(255,255,255,0.3);">
                                    <i class="fas fa-store"></i>
                                </div>
                                <div class="restaurant-rating"><i class="fas fa-star"></i> <%= r.getRating() %></div>
                            </div>
                            <div class="restaurant-info">
                                <h5><%= r.getName() %></h5>
                                <div class="restaurant-meta mb-2">
                                    <span><i class="fas fa-tag"></i> <%= r.getCuisine() %></span>
                                    <span><i class="fas fa-clock"></i> <%= r.getDeliveryTime() %></span>
                                </div>
                                <div class="d-flex justify-content-between align-items-center">
                                    <span class="restaurant-badge"><i class="fas fa-motorcycle"></i> Free delivery</span>
                                    <small>Min. &#8377;<%= r.getMinOrder() %></small>
                                </div>
                            </div>
                        </div>
                    </a>
                </div>
                <% } %>
            </div>
            <div class="text-center mt-4">
                <a href="<%= request.getContextPath() %>/user/browse.jsp" class="btn btn-primary btn-lg"><i class="fas fa-search"></i> View All Restaurants</a>
            </div>
        </div>
    </section>

    <section class="section bg-pattern" style="background:var(--dark);">
        <div class="container">
            <div class="row align-items-center">
                <div class="col-lg-6 text-white">
                    <h2 style="font-size:2.2rem;font-weight:700;">Download Our <span style="background:var(--gradient-1);-webkit-background-clip:text;-webkit-text-fill-color:transparent;">Mobile App</span></h2>
                    <p style="color:var(--gray-400);margin-bottom:2rem;font-size:1.1rem;">Order food on the go! Get exclusive app-only discounts and track your delivery in real-time.</p>
                    <div class="d-flex gap-3">
                        <a href="#" class="btn btn-dark btn-lg" style="border:2px solid var(--gray-600);padding:0.8rem 2rem;"><i class="fab fa-google-play"></i> Google Play</a>
                        <a href="#" class="btn btn-dark btn-lg" style="border:2px solid var(--gray-600);padding:0.8rem 2rem;"><i class="fab fa-apple"></i> App Store</a>
                    </div>
                </div>
                <div class="col-lg-6 text-center mt-4 mt-lg-0">
                    <i class="fas fa-mobile-screen-button" style="font-size:12rem;color:var(--primary);opacity:0.3;"></i>
                </div>
            </div>
        </div>
    </section>

    <section class="section bg-white">
        <div class="container">
            <div class="row g-4">
                <div class="col-md-4">
                    <div class="card border-0 shadow-sm p-4 text-center h-100">
                        <div style="font-size:3rem;color:var(--primary);margin-bottom:1rem;"><i class="fas fa-motorcycle"></i></div>
                        <h5 style="font-weight:600;">Lightning Fast Delivery</h5>
                        <p style="color:var(--gray-600);">Hot food delivered to your doorstep in 30 minutes or less, guaranteed!</p>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card border-0 shadow-sm p-4 text-center h-100">
                        <div style="font-size:3rem;color:var(--secondary);margin-bottom:1rem;"><i class="fas fa-shield-halved"></i></div>
                        <h5 style="font-weight:600;">Safe & Hygienic</h5>
                        <p style="color:var(--gray-600);">All restaurants follow strict hygiene protocols. Your safety is our priority.</p>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card border-0 shadow-sm p-4 text-center h-100">
                        <div style="font-size:3rem;color:var(--success);margin-bottom:1rem;"><i class="fas fa-headset"></i></div>
                        <h5 style="font-weight:600;">24/7 Support</h5>
                        <p style="color:var(--gray-600);">Our support team is always here to help with any questions or concerns.</p>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <footer class="footer">
        <div class="container">
            <div class="row g-4">
                <div class="col-lg-4">
                    <h5><i class="fas fa-utensils" style="color:var(--primary);"></i> FoodieExpress</h5>
                    <p style="color:var(--gray-400);font-size:0.9rem;">Delivering happiness one meal at a time. Order from the best restaurants near you and enjoy delicious food delivered hot & fresh.</p>
                    <div class="d-flex gap-3 mt-3">
                        <a href="#" style="color:white;font-size:1.2rem;"><i class="fab fa-facebook"></i></a>
                        <a href="#" style="color:white;font-size:1.2rem;"><i class="fab fa-twitter"></i></a>
                        <a href="#" style="color:white;font-size:1.2rem;"><i class="fab fa-instagram"></i></a>
                        <a href="#" style="color:white;font-size:1.2rem;"><i class="fab fa-youtube"></i></a>
                    </div>
                </div>
                <div class="col-6 col-lg-2"><h5>Quick Links</h5><a href="#">Home</a><a href="#">About Us</a><a href="#">Restaurants</a><a href="#">Careers</a><a href="#">Contact</a></div>
                <div class="col-6 col-lg-2"><h5>For Restaurants</h5><a href="#">Partner With Us</a><a href="#">Sign Up</a><a href="#">Resources</a><a href="#">Blog</a><a href="#">FAQs</a></div>
                <div class="col-6 col-lg-2"><h5>Legal</h5><a href="#">Privacy Policy</a><a href="#">Terms of Service</a><a href="#">Refund Policy</a><a href="#">Security</a></div>
                <div class="col-6 col-lg-2"><h5>Contact</h5><a href="#"><i class="fas fa-phone"></i> +91-9876543210</a><a href="#"><i class="fas fa-envelope"></i> support@foodieexpress.com</a><a href="#"><i class="fas fa-map-marker-alt"></i> Bangalore, India</a></div>
            </div>
            <div class="footer-bottom">&copy; 2026 FoodieExpress. All rights reserved. Made with <i class="fas fa-heart" style="color:var(--primary);"></i> for food lovers.</div>
        </div>
    </footer>

    <script src="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/js/bootstrap.bundle.min.js"></script>
    <script src="js/script.js"></script>
</body>
</html>
