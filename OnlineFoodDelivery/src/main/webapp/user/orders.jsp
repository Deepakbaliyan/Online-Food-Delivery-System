<%@ page import="com.food.dao.*, com.food.model.*, java.util.*" %>
<%@ page errorPage="../error.jsp" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    OrderDAO orderDAO = new OrderDAO();
    CartDAO cartDAO = new CartDAO();
    int cartCount = cartDAO.countByUser(user.getId());
    List<Order> orders = orderDAO.getByUser(user.getId());
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Orders - FoodieExpress</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="../css/style.css">
</head>
<body>
    <nav class="navbar">
        <div class="container">
            <a class="navbar-brand" href="../"><i class="fas fa-utensils"></i> Foodie<span>Express</span></a>
            <div>
                <a href="dashboard.jsp" class="nav-link d-inline"><i class="fas fa-home"></i> Home</a>
                <a href="browse.jsp" class="nav-link d-inline"><i class="fas fa-search"></i> Browse</a>
                <a href="orders.jsp" class="nav-link d-inline active"><i class="fas fa-shopping-bag"></i> Orders</a>
                <a href="cart.jsp" class="btn btn-outline btn-sm position-relative">
                    <i class="fas fa-shopping-cart"></i> Cart
                    <% if (cartCount > 0) { %><span class="badge-cart"><%= cartCount %></span><% } %>
                </a>
                <a href="../auth/logout" class="btn btn-outline btn-sm"><i class="fas fa-sign-out-alt"></i> Logout</a>
            </div>
        </div>
    </nav>

    <div class="dashboard-header"><div class="container"><h2><i class="fas fa-shopping-bag"></i> My Orders</h2><p>Track and view your order history</p></div></div>
    <div class="container my-4">
        <% if (session.getAttribute("success") != null) { %><div class="alert alert-success"><%= session.getAttribute("success") %><% session.removeAttribute("success"); %></div><% } %>

        <% if (orders.isEmpty()) { %>
            <div class="empty-state"><i class="fas fa-shopping-bag"></i><h5>No orders yet</h5><p>Place your first order and track it here</p><a href="browse.jsp" class="btn btn-primary btn-lg"><i class="fas fa-utensils"></i> Order Now</a></div>
        <% } else { %>
            <div class="row">
                <% for (Order o : orders) { %>
                <div class="col-md-6 mb-3">
                    <div class="card"><div class="card-body">
                        <div class="d-flex justify-content-between align-items-start mb-2">
                            <div>
                                <h5 class="fw-bold mb-1"><%= o.getRestaurantName() %></h5>
                                <small class="text-muted"><i class="far fa-calendar"></i> <%= new java.text.SimpleDateFormat("dd MMM yyyy, hh:mm a").format(o.getOrderedAt()) %></small>
                            </div>
                            <span class="status-badge status-<%= o.getStatus() %>"><%= o.getStatus().replace("_"," ") %></span>
                        </div>
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <p class="mb-0" style="font-size:0.85rem;">
                                    <strong>Order #<%= o.getOrderNumber() %></strong>
                                </p>
                                <div style="font-size:0.8rem;color:var(--gray-600);">
                                    <% for (OrderItem oi : o.getItems()) { %>
                                        <span><%= oi.getMenuItemName() %> x<%= oi.getQuantity() %></span><%= o.getItems().indexOf(oi) < o.getItems().size()-1 ? ", " : "" %>
                                    <% } %>
                                </div>
                            </div>
                            <div class="text-end">
                                <strong class="text-primary fs-5">&#8377;<%= String.format("%.0f", o.getFinalAmount()) %></strong>
                                <br><span class="badge bg-info"><%= o.getPaymentMethod().toUpperCase() %></span>
                            </div>
                        </div>
                    </div></div>
                </div>
                <% } %>
            </div>
        <% } %>
    </div>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/js/bootstrap.bundle.min.js"></script>
    <script src="../js/script.js"></script>
</body>
</html>
