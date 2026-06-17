<%@ page import="com.food.dao.*, com.food.model.*, java.util.*" %>
<%@ page errorPage="../error.jsp" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    RestaurantDAO restDAO = new RestaurantDAO();
    MenuDAO menuDAO = new MenuDAO();
    CartDAO cartDAO = new CartDAO();
    int cartCount = cartDAO.countByUser(user.getId());
    String search = request.getParameter("search");
    String cuisine = request.getParameter("cuisine");
    String restIdParam = request.getParameter("restaurantId");

    List<Restaurant> restaurants = new ArrayList<>();
    if (restIdParam != null && !restIdParam.isEmpty()) {
        Restaurant single = restDAO.getById(Integer.parseInt(restIdParam));
        if (single != null) restaurants.add(single);
    } else if (search != null || cuisine != null) {
        restaurants = restDAO.search(search, cuisine);
    } else {
        restaurants = restDAO.getApproved();
    }
    List<String> cuisinesList = restDAO.getCuisines();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Browse Restaurants - FoodieExpress</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="../css/style.css">
</head>
<body>
    <nav class="navbar">
        <div class="container">
            <a class="navbar-brand" href="../"><i class="fas fa-utensils"></i> Foodie<span>Express</span></a>
            <div style="display:flex;align-items:center;gap:0.5rem;">
                <a href="dashboard.jsp" class="nav-link d-inline"><i class="fas fa-home"></i> Home</a>
                <a href="browse.jsp" class="nav-link d-inline active"><i class="fas fa-search"></i> Browse</a>
                <a href="orders.jsp" class="nav-link d-inline"><i class="fas fa-shopping-bag"></i> Orders</a>
                <a href="cart.jsp" class="btn btn-outline btn-sm position-relative">
                    <i class="fas fa-shopping-cart"></i> Cart
                    <% if (cartCount > 0) { %><span class="badge-cart"><%= cartCount %></span><% } %>
                </a>
                <a href="../auth/logout" class="btn btn-outline btn-sm"><i class="fas fa-sign-out-alt"></i> Logout</a>
            </div>
        </div>
    </nav>

    <div class="container my-4">
        <div class="row">
            <div class="col-lg-3 mb-4">
                <div class="card"><div class="card-body">
                    <h5 class="fw-bold mb-3"><i class="fas fa-filter text-primary"></i> Filters</h5>
                    <form action="browse.jsp" method="get">
                        <div class="form-group">
                            <label class="form-label">Search</label>
                            <input type="text" name="search" class="form-control" value="<%= search != null ? search : "" %>" placeholder="Restaurant name...">
                        </div>
                        <div class="form-group">
                            <label class="form-label">Cuisine</label>
                            <select name="cuisine" class="form-control">
                                <option value="">All Cuisines</option>
                                <% for (String c : cuisinesList) { %>
                                <option value="<%= c %>" <%= c.equals(cuisine) ? "selected" : "" %>><%= c %></option>
                                <% } %>
                            </select>
                        </div>
                        <button type="submit" class="btn btn-primary btn-block"><i class="fas fa-search"></i> Apply Filters</button>
                        <a href="browse.jsp" class="btn btn-outline btn-block mt-2"><i class="fas fa-undo"></i> Reset</a>
                    </form>
                </div></div>
            </div>
            <div class="col-lg-9">
                <h4 class="fw-bold mb-3"><%= restaurants.size() %> Restaurant<%= restaurants.size() != 1 ? "s" : "" %> Found</h4>
                <div class="row g-3">
                    <% for (Restaurant r : restaurants) { 
                        List<MenuItem> menuItems = menuDAO.getByRestaurant(r.getId());
                    %>
                    <div class="col-12">
                        <div class="card"><div class="card-body">
                            <div class="row">
                                <div class="col-md-8">
                                    <div class="d-flex align-items-start gap-3">
                                        <div style="width:70px;height:70px;border-radius:var(--radius-sm);background:linear-gradient(135deg,<%= r.getRating() >= 4.5 ? "#FF6B35" : "#004E89" %>,<%= r.getRating() >= 4.5 ? "#FFB347" : "#1A6FB5" %>);display:flex;align-items:center;justify-content:center;font-size:1.8rem;color:rgba(255,255,255,0.4);flex-shrink:0;"><i class="fas fa-store"></i></div>
                                        <div>
                                            <h5 class="fw-bold mb-1"><%= r.getName() %> <span style="background:#FFB800;color:white;padding:2px 8px;border-radius:50px;font-size:0.75rem;"><i class="fas fa-star"></i> <%= r.getRating() %></span></h5>
                                            <div class="d-flex gap-3 flex-wrap mb-2" style="font-size:0.85rem;color:var(--gray-600);">
                                                <span><i class="fas fa-tag"></i> <%= r.getCuisine() %></span>
                                                <span><i class="fas fa-clock"></i> <%= r.getDeliveryTime() %></span>
                                                <span><i class="fas fa-motorcycle"></i> &#8377;<%= r.getDeliveryFee() %> delivery</span>
                                                <span>Min &#8377;<%= r.getMinOrder() %></span>
                                            </div>
                                            <p style="font-size:0.85rem;color:var(--gray-600);"><%= r.getDescription() != null ? (r.getDescription().length() > 100 ? r.getDescription().substring(0,100)+"..." : r.getDescription()) : "" %></p>
                                        </div>
                                    </div>
                                </div>
                                <div class="col-md-4 text-md-end mt-2 mt-md-0">
                                    <a class="btn btn-primary btn-sm" data-bs-toggle="collapse" href="#menu-<%= r.getId() %>"><i class="fas fa-book-open"></i> View Menu (<%= menuItems.size() %>)</a>
                                </div>
                            </div>
                            <div class="collapse mt-3" id="menu-<%= r.getId() %>">
                                <hr>
                                <% if (menuItems.isEmpty()) { %>
                                    <div class="empty-state"><i class="fas fa-utensils"></i><p>No menu items available</p></div>
                                <% } else { %>
                                    <% String currentCategory = ""; for (MenuItem m : menuItems) { %>
                                        <% if (m.getCategoryName() != null && !m.getCategoryName().equals(currentCategory)) { currentCategory = m.getCategoryName(); %>
                                            <h6 class="mt-3 mb-2 fw-bold" style="color:var(--primary);"><i class="fas fa-folder"></i> <%= currentCategory %></h6>
                                        <% } %>
                                        <div class="menu-item-card">
                                            <div style="width:80px;height:80px;border-radius:var(--radius-sm);background:linear-gradient(135deg,#e0e0e0,#f5f5f5);display:flex;align-items:center;justify-content:center;font-size:2rem;color:#bbb;"><i class="fas fa-<%= m.isVegetarian() ? "leaf" : "drumstick-bite" %>"></i></div>
                                            <div class="menu-item-details">
                                                <h6><%= m.isVegetarian() ? "<span class='veg-badge'><i class='fas fa-circle'></i></span>" : "<span class='non-veg-badge'><i class='fas fa-circle'></i></span>" %> <%= m.getName() %></h6>
                                                <p><%= m.getDescription() != null ? m.getDescription() : "" %></p>
                                                <div class="d-flex justify-content-between align-items-center">
                                                    <div>
                                                        <span class="menu-item-price">&#8377;<%= String.format("%.0f", m.getDiscountPrice() != null ? m.getDiscountPrice() : m.getPrice()) %></span>
                                                        <% if (m.getDiscountPrice() != null) { %><span class="menu-item-old-price">&#8377;<%= String.format("%.0f", m.getPrice()) %></span><% } %>
                                                        <span class="ms-2" style="font-size:0.75rem;color:var(--gray-500);"><i class="far fa-clock"></i> <%= m.getPreparationTime() %> min</span>
                                                    </div>
                                                    <form action="../cart/add" method="post">
                                                        <input type="hidden" name="menuItemId" value="<%= m.getId() %>">
                                                        <button type="submit" class="btn btn-primary btn-sm"><i class="fas fa-plus"></i> Add</button>
                                                    </form>
                                                </div>
                                            </div>
                                        </div>
                                    <% } %>
                                <% } %>
                            </div>
                        </div></div>
                    </div>
                    <% } %>
                    <% if (restaurants.isEmpty()) { %>
                    <div class="col-12"><div class="empty-state"><i class="fas fa-search"></i><h5>No restaurants found</h5><p>Try adjusting your search or filters</p><a href="browse.jsp" class="btn btn-primary"><i class="fas fa-undo"></i> Reset Filters</a></div></div>
                    <% } %>
                </div>
            </div>
        </div>
    </div>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/js/bootstrap.bundle.min.js"></script>
    <script src="../js/script.js"></script>
</body>
</html>
