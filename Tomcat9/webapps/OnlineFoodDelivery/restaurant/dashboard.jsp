<%@ page import="com.food.dao.*, com.food.model.*, java.util.*" %>
<%@ page errorPage="../error.jsp" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !user.getRole().equals("restaurant")) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    RestaurantDAO restDAO = new RestaurantDAO();
    Restaurant rest = restDAO.getByUserId(user.getId());
    MenuDAO menuDAO = new MenuDAO();
    OrderDAO orderDAO = new OrderDAO();
    int menuCount = 0;
    List<Order> orders = new ArrayList<>();
    if (rest != null) {
        menuCount = menuDAO.countByRestaurant(rest.getId());
        orders = orderDAO.getByRestaurant(rest.getId());
    }
    int pendingOrders = 0, preparingOrders = 0;
    for (Order o : orders) {
        if ("pending".equals(o.getStatus()) || "confirmed".equals(o.getStatus())) pendingOrders++;
        if ("preparing".equals(o.getStatus())) preparingOrders++;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Restaurant Dashboard - FoodieExpress</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="../css/style.css">
</head>
<body>
    <nav class="navbar">
        <div class="container">
            <a class="navbar-brand" href="../"><i class="fas fa-utensils"></i> Foodie<span>Express</span></a>
            <div>
                <a href="dashboard.jsp" class="nav-link d-inline"><i class="fas fa-tachometer-alt"></i> Dashboard</a>
                <a href="menu.jsp" class="nav-link d-inline"><i class="fas fa-book"></i> Menu</a>
                <a href="orders.jsp" class="nav-link d-inline"><i class="fas fa-shopping-bag"></i> Orders</a>
                <a href="../auth/logout" class="btn btn-outline btn-sm"><i class="fas fa-sign-out-alt"></i> Logout</a>
            </div>
        </div>
    </nav>
    <div class="dashboard-header"><div class="container"><h2><i class="fas fa-store"></i> <%= rest != null ? rest.getName() : "Restaurant" %> Dashboard</h2><p>Manage your restaurant and orders</p></div></div>
    <div class="container my-4">
        <div class="row g-3 mb-4">
            <div class="col-md-3"><div class="stat-card"><div class="stat-icon orange"><i class="fas fa-utensils"></i></div><div class="stat-info"><h3><%= menuCount %></h3><p>Menu Items</p></div></div></div>
            <div class="col-md-3"><div class="stat-card"><div class="stat-icon blue"><i class="fas fa-clock"></i></div><div class="stat-info"><h3><%= pendingOrders %></h3><p>Pending Orders</p></div></div></div>
            <div class="col-md-3"><div class="stat-card"><div class="stat-icon green"><i class="fas fa-fire"></i></div><div class="stat-info"><h3><%= preparingOrders %></h3><p>Preparing</p></div></div></div>
            <div class="col-md-3"><div class="stat-card"><div class="stat-icon purple"><i class="fas fa-list"></i></div><div class="stat-info"><h3><%= orders.size() %></h3><p>Total Orders</p></div></div></div>
        </div>

        <% if (rest != null && rest.getStatus().equals("pending")) { %>
        <div class="alert alert-warning"><i class="fas fa-info-circle"></i> Your restaurant is pending admin approval. You can manage your menu while waiting.</div>
        <% } %>

        <div class="row g-4">
            <div class="col-md-8">
                <div class="card"><div class="card-body">
                    <h5 class="fw-bold mb-3"><i class="fas fa-clock text-primary"></i> Recent Orders</h5>
                    <div class="table-container"><table class="table">
                        <thead><tr><th>Order #</th><th>Customer</th><th>Items</th><th>Amount</th><th>Status</th></tr></thead>
                        <tbody>
                            <% for (Order o : orders) { if (orders.indexOf(o) > 5) break; %>
                            <tr>
                                <td><strong><%= o.getOrderNumber() %></strong></td>
                                <td><%= o.getUserName() %></td>
                                <td><%= o.getItems().size() %> items</td>
                                <td>&#8377;<%= String.format("%.0f", o.getFinalAmount()) %></td>
                                <td><span class="status-badge status-<%= o.getStatus() %>"><%= o.getStatus().replace("_"," ") %></span></td>
                            </tr>
                            <% } %>
                            <% if (orders.isEmpty()) { %><tr><td colspan="5" class="text-center">No orders received yet</td></tr><% } %>
                        </tbody>
                    </table></div>
                    <% if (!orders.isEmpty()) { %><a href="orders.jsp" class="btn btn-outline btn-sm">View All Orders</a><% } %>
                </div></div>
            </div>
            <div class="col-md-4">
                <div class="card"><div class="card-body">
                    <h5 class="fw-bold mb-3"><i class="fas fa-cog text-primary"></i> Quick Actions</h5>
                    <div class="d-grid gap-2">
                        <a href="menu.jsp" class="btn btn-outline"><i class="fas fa-plus"></i> Manage Menu</a>
                        <a href="orders.jsp" class="btn btn-outline"><i class="fas fa-truck"></i> View Orders</a>
                        <a href="../index.jsp" class="btn btn-primary"><i class="fas fa-home"></i> View Site</a>
                    </div>
                </div></div>
                <% if (rest != null) { %>
                <div class="card mt-3"><div class="card-body">
                    <h5 class="fw-bold mb-3"><i class="fas fa-info-circle text-primary"></i> Restaurant Info</h5>
                    <p class="mb-1"><strong>Cuisine:</strong> <%= rest.getCuisine() %></p>
                    <p class="mb-1"><strong>Delivery:</strong> &#8377;<%= rest.getDeliveryFee() %></p>
                    <p class="mb-1"><strong>Min Order:</strong> &#8377;<%= rest.getMinOrder() %></p>
                    <p class="mb-0"><strong>Time:</strong> <%= rest.getDeliveryTime() %></p>
                </div></div>
                <% } %>
            </div>
        </div>
    </div>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/js/bootstrap.bundle.min.js"></script>
    <script src="../js/script.js"></script>
</body>
</html>
