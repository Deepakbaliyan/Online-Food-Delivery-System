<%@ page import="com.food.dao.*, com.food.model.*, java.util.*" %>
<%@ page errorPage="../error.jsp" %>
<%
    User admin = (User) session.getAttribute("user");
    if (admin == null || !admin.getRole().equals("admin")) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    UserDAO userDAO = new UserDAO();
    RestaurantDAO restDAO = new RestaurantDAO();
    OrderDAO orderDAO = new OrderDAO();
    int totalCustomers = userDAO.countByRole("customer");
    int totalRestaurants = userDAO.countByRole("restaurant");
    int totalDelivery = userDAO.countByRole("delivery");
    int totalOrders = orderDAO.getAll().size();
    double revenue = orderDAO.getTotalRevenue();
    List<Order> recentOrders = orderDAO.getAll();
    if (recentOrders.size() > 5) recentOrders = recentOrders.subList(0, 5);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard - FoodieExpress</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="../css/style.css">
</head>
<body>
    <%@ include file="../includes/admin-nav.jsp" %>
    <div class="dashboard-header"><div class="container"><h2><i class="fas fa-tachometer-alt"></i> Admin Dashboard</h2><p>Manage your food delivery platform</p></div></div>
    <div class="container my-4">
        <% if (session.getAttribute("success") != null) { %><div class="alert alert-success"><%= session.getAttribute("success") %><% session.removeAttribute("success"); %></div><% } %>
        <% if (session.getAttribute("error") != null) { %><div class="alert alert-danger"><%= session.getAttribute("error") %><% session.removeAttribute("error"); %></div><% } %>

        <div class="row g-3 mb-4">
            <div class="col-md-3"><div class="stat-card"><div class="stat-icon orange"><i class="fas fa-users"></i></div><div class="stat-info"><h3><%= totalCustomers %></h3><p>Total Customers</p></div></div></div>
            <div class="col-md-3"><div class="stat-card"><div class="stat-icon blue"><i class="fas fa-store"></i></div><div class="stat-info"><h3><%= totalRestaurants %></h3><p>Restaurants</p></div></div></div>
            <div class="col-md-3"><div class="stat-card"><div class="stat-icon green"><i class="fas fa-motorcycle"></i></div><div class="stat-info"><h3><%= totalDelivery %></h3><p>Delivery Agents</p></div></div></div>
            <div class="col-md-3"><div class="stat-card"><div class="stat-icon purple"><i class="fas fa-truck"></i></div><div class="stat-info"><h3><%= totalOrders %></h3><p>Total Orders</p></div></div></div>
        </div>

        <div class="row g-4">
            <div class="col-md-8">
                <div class="card"><div class="card-body">
                    <h5 class="fw-bold mb-3"><i class="fas fa-clock text-primary"></i> Recent Orders</h5>
                    <div class="table-container"><table class="table">
                        <thead><tr><th>Order #</th><th>Customer</th><th>Restaurant</th><th>Amount</th><th>Status</th></tr></thead>
                        <tbody>
                            <% for (Order o : recentOrders) { %>
                            <tr><td><strong><%= o.getOrderNumber() %></strong></td><td><%= o.getUserName() %></td><td><%= o.getRestaurantName() %></td>
                                <td>&#8377;<%= String.format("%.0f", o.getFinalAmount()) %></td>
                                <td><span class="status-badge status-<%= o.getStatus() %>"><%= o.getStatus().replace("_"," ") %></span></td></tr>
                            <% } %>
                            <% if (recentOrders.isEmpty()) { %><tr><td colspan="5" class="text-center">No orders yet</td></tr><% } %>
                        </tbody>
                    </table></div>
                </div></div>
            </div>
            <div class="col-md-4">
                <div class="card"><div class="card-body">
                    <h5 class="fw-bold mb-3"><i class="fas fa-cog text-primary"></i> Quick Actions</h5>
                    <div class="d-grid gap-2">
                        <a href="manage-users.jsp" class="btn btn-outline"><i class="fas fa-users"></i> Manage Users</a>
                        <a href="manage-restaurants.jsp" class="btn btn-outline"><i class="fas fa-store"></i> Manage Restaurants</a>
                        <a href="manage-delivery.jsp" class="btn btn-outline"><i class="fas fa-motorcycle"></i> Manage Delivery</a>
                        <a href="<%= request.getContextPath() %>/index.jsp" class="btn btn-primary"><i class="fas fa-home"></i> View Website</a>
                    </div>
                </div></div>
                <div class="card mt-3"><div class="card-body">
                    <h5 class="fw-bold mb-3"><i class="fas fa-chart-line text-primary"></i> Revenue</h5>
                    <h2 class="text-primary fw-bold">&#8377;<%= String.format("%,.0f", revenue) %></h2>
                    <p class="text-muted mb-0">Total revenue from completed orders</p>
                </div></div>
            </div>
        </div>
    </div>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/js/bootstrap.bundle.min.js"></script>
    <script src="../js/script.js"></script>
</body>
</html>
