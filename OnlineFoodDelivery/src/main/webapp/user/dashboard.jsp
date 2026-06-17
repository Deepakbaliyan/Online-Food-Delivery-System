<%@ page import="com.food.dao.*, com.food.model.*, java.util.*" %>
<%@ page errorPage="../error.jsp" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !user.getRole().equals("customer")) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    RestaurantDAO restDAO = new RestaurantDAO();
    List<Restaurant> restaurants = restDAO.getApproved();
    List<String> cuisines = restDAO.getCuisines();
    if (restaurants.size() > 6) restaurants = restaurants.subList(0, 6);
    CartDAO cartDAO = new CartDAO();
    int cartCount = cartDAO.countByUser(user.getId());
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>FoodieExpress - Discover Food</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="../css/style.css">
</head>
<body>
    <nav class="navbar">
        <div class="container">
            <a class="navbar-brand" href="../"><i class="fas fa-utensils"></i> Foodie<span>Express</span></a>
            <div style="display:flex;align-items:center;gap:0.5rem;">
                <a href="dashboard.jsp" class="nav-link d-inline active"><i class="fas fa-home"></i> Home</a>
                <a href="browse.jsp" class="nav-link d-inline"><i class="fas fa-search"></i> Browse</a>
                <a href="orders.jsp" class="nav-link d-inline"><i class="fas fa-shopping-bag"></i> Orders</a>
                <a href="cart.jsp" class="btn btn-outline btn-sm position-relative">
                    <i class="fas fa-shopping-cart"></i> Cart
                    <% if (cartCount > 0) { %><span class="badge-cart"><%= cartCount %></span><% } %>
                </a>
                <div class="dropdown d-inline">
                    <button class="btn btn-outline btn-sm dropdown-toggle" data-bs-toggle="dropdown">
                        <i class="fas fa-user"></i> Hi, <%= user.getName().split(" ")[0] %>
                    </button>
                    <ul class="dropdown-menu">
                        <li><a class="dropdown-item" href="../auth/logout"><i class="fas fa-sign-out-alt"></i> Logout</a></li>
                    </ul>
                </div>
            </div>
        </div>
    </nav>

    <section class="hero-section" style="min-height:50vh;padding:3rem 0;">
        <div class="container hero-content">
            <h1 style="font-size:2.5rem;font-weight:700;color:white;">What's on your mind?</h1>
            <p style="color:var(--gray-400);font-size:1.1rem;margin-bottom:1.5rem;">Search from <%= restaurants.size() %>+ restaurants near you</p>
            <form action="browse.jsp" class="hero-search" method="get">
                <input type="text" name="search" placeholder="Search for restaurants or cuisines..." required>
                <button type="submit"><i class="fas fa-search"></i> Search</button>
            </form>
        </div>
    </section>

    <section class="section bg-white">
        <div class="container">
            <div class="section-header">
                <h2 class="section-title">Browse by <span class="text-primary">Cuisine</span></h2>
                <p class="section-subtitle">What are you craving today?</p>
            </div>
            <div class="row g-3">
                <% int ci = 0; for (String c : cuisines) { ci++; %>
                <div class="col-6 col-md-2">
                    <a href="browse.jsp?cuisine=<%= c %>" style="text-decoration:none;color:inherit;">
                        <div class="category-card animate-fade-in-up" style="animation-delay:<%= (ci*0.1) %>s">
                            <div class="category-icon" style="background:linear-gradient(135deg, <%= ci % 2 == 0 ? "#FF6B35" : "#004E89" %>, <%= ci % 2 == 0 ? "#FFB347" : "#1A6FB5" %>);"><i class="fas fa-<%= ci % 2 == 0 ? "pizza-slice" : "bowl-food" %>"></i></div>
                            <h5><%= c %></h5>
                        </div>
                    </a>
                </div>
                <% } %>
            </div>
        </div>
    </section>

    <section class="section">
        <div class="container">
            <div class="d-flex justify-content-between align-items-center mb-4">
                <div><h2 class="section-title mb-0">Top <span class="text-primary">Restaurants</span></h2><p class="text-muted mb-0">Hand-picked for you</p></div>
                <a href="browse.jsp" class="btn btn-outline">View All <i class="fas fa-arrow-right"></i></a>
            </div>
            <div class="row g-4">
                <% for (Restaurant r : restaurants) { %>
                <div class="col-md-6 col-lg-4">
                    <a href="browse.jsp?restaurantId=<%= r.getId() %>" style="text-decoration:none;color:inherit;">
                        <div class="card restaurant-card h-100">
                            <div style="position:relative;">
                                <div style="height:160px;background:linear-gradient(135deg, <%= r.getCuisine().equals("North Indian") ? "#FF6B35" : r.getCuisine().equals("Chinese") ? "#E74C3C" : r.getCuisine().equals("Italian") ? "#27AE60" : "#004E89" %>, #16213E);display:flex;align-items:center;justify-content:center;font-size:2.5rem;color:rgba(255,255,255,0.2);"><i class="fas fa-store"></i></div>
                                <div class="restaurant-rating"><i class="fas fa-star"></i> <%= r.getRating() %></div>
                            </div>
                            <div class="restaurant-info">
                                <h5><%= r.getName() %></h5>
                                <div class="restaurant-meta mb-2">
                                    <span><i class="fas fa-tag"></i> <%= r.getCuisine() %></span>
                                    <span><i class="fas fa-clock"></i> <%= r.getDeliveryTime() %></span>
                                    <span><i class="fas fa-motorcycle"></i> &#8377;<%= r.getDeliveryFee() %></span>
                                </div>
                            </div>
                        </div>
                    </a>
                </div>
                <% } %>
            </div>
        </div>
    </section>

    <script src="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/js/bootstrap.bundle.min.js"></script>
    <script src="../js/script.js"></script>
</body>
</html>
