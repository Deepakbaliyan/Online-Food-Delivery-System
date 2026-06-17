<%@ page import="com.food.dao.*, com.food.model.*, java.util.*" %>
<%@ page errorPage="../error.jsp" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !user.getRole().equals("delivery")) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    DeliveryDAO deliveryDAO = new DeliveryDAO();
    OrderDAO orderDAO = new OrderDAO();
    List<Order> availableOrders = orderDAO.getPendingForDelivery();
    List<Delivery> myDeliveries = deliveryDAO.getByAgent(user.getId());
    int activeDeliveries = 0, completedDeliveries = 0;
    for (Delivery d : myDeliveries) {
        if ("delivered".equals(d.getStatus())) completedDeliveries++;
        else activeDeliveries++;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Delivery Dashboard - FoodieExpress</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="../css/style.css">
</head>
<body>
    <nav class="navbar">
        <div class="container">
            <a class="navbar-brand" href="../"><i class="fas fa-utensils"></i> Foodie<span>Express</span></a>
            <div>
                <a href="dashboard.jsp" class="nav-link d-inline active"><i class="fas fa-tachometer-alt"></i> Dashboard</a>
                <a href="../auth/logout" class="btn btn-outline btn-sm"><i class="fas fa-sign-out-alt"></i> Logout</a>
            </div>
        </div>
    </nav>
    <div class="dashboard-header"><div class="container">
        <h2><i class="fas fa-motorcycle"></i> Delivery Dashboard</h2>
        <p>Welcome, <%= user.getName() %>! Find and deliver orders.</p>
    </div></div>
    <div class="container my-4">
        <% if (session.getAttribute("success") != null) { %><div class="alert alert-success"><%= session.getAttribute("success") %><% session.removeAttribute("success"); %></div><% } %>

        <div class="row g-3 mb-4">
            <div class="col-md-4"><div class="stat-card"><div class="stat-icon blue"><i class="fas fa-clock"></i></div><div class="stat-info"><h3><%= activeDeliveries %></h3><p>Active Deliveries</p></div></div></div>
            <div class="col-md-4"><div class="stat-card"><div class="stat-icon green"><i class="fas fa-check-circle"></i></div><div class="stat-info"><h3><%= completedDeliveries %></h3><p>Completed</p></div></div></div>
            <div class="col-md-4"><div class="stat-card"><div class="stat-icon orange"><i class="fas fa-tasks"></i></div><div class="stat-info"><h3><%= availableOrders.size() %></h3><p>Available Orders</p></div></div></div>
        </div>

        <div class="row g-4">
            <div class="col-lg-6">
                <div class="card"><div class="card-body">
                    <h5 class="fw-bold mb-3"><i class="fas fa-clock text-primary"></i> Available Orders for Pickup</h5>
                    <% if (availableOrders.isEmpty()) { %>
                        <div class="empty-state"><i class="fas fa-check-circle" style="color:var(--success);"></i><p>No pending orders right now. Check back soon!</p></div>
                    <% } else { %>
                        <% for (Order o : availableOrders) { %>
                        <div class="card mb-2 border"><div class="card-body p-3">
                            <div class="d-flex justify-content-between align-items-start">
                                <div>
                                    <h6 class="fw-bold mb-1"><i class="fas fa-store text-primary"></i> <%= o.getRestaurantName() %></h6>
                                    <p class="mb-0" style="font-size:0.8rem;color:var(--gray-600);"><i class="fas fa-user"></i> <%= o.getUserName() %></p>
                                    <p class="mb-0" style="font-size:0.8rem;color:var(--gray-600);"><i class="fas fa-map-marker-alt"></i> <%= o.getDeliveryAddress() != null && o.getDeliveryAddress().length() > 50 ? o.getDeliveryAddress().substring(0,50)+"..." : o.getDeliveryAddress() %></p>
                                </div>
                                <div class="text-end">
                                    <span class="fw-bold text-primary">&#8377;<%= String.format("%.0f", o.getFinalAmount()) %></span>
                                    <p class="mb-0" style="font-size:0.75rem;color:var(--gray-600);">Order #<%= o.getOrderNumber() %></p>
                                </div>
                            </div>
                        </div></div>
                        <% } %>
                    <% } %>
                </div></div>
            </div>
            <div class="col-lg-6">
                <div class="card"><div class="card-body">
                    <h5 class="fw-bold mb-3"><i class="fas fa-list text-primary"></i> My Deliveries</h5>
                    <% if (myDeliveries.isEmpty()) { %>
                        <div class="empty-state"><i class="fas fa-motorcycle"></i><p>No deliveries assigned yet</p></div>
                    <% } else { %>
                        <div class="table-container"><table class="table">
                            <thead><tr><th>Order #</th><th>Customer</th><th>Status</th><th>Action</th></tr></thead>
                            <tbody>
                                <% for (Delivery d : myDeliveries) { %>
                                <tr>
                                    <td><strong><%= d.getOrderNumber() %></strong></td>
                                    <td><%= d.getCustomerName() %></td>
                                    <td><span class="status-badge status-<%= d.getStatus() %>"><%= d.getStatus().replace("_"," ") %></span></td>
                                    <td>
                                        <% if ("assigned".equals(d.getStatus())) { %>
                                            <form action="../delivery/pickup" method="post" style="display:inline;">
                                                <input type="hidden" name="deliveryId" value="<%= d.getId() %>">
                                                <button class="btn btn-warning btn-sm"><i class="fas fa-box"></i> Pick Up</button>
                                            </form>
                                        <% } else if ("picked_up".equals(d.getStatus()) || "in_transit".equals(d.getStatus())) { %>
                                            <form action="../delivery/deliver" method="post" style="display:inline;">
                                                <input type="hidden" name="deliveryId" value="<%= d.getId() %>">
                                                <button class="btn btn-success btn-sm"><i class="fas fa-check"></i> Mark Delivered</button>
                                            </form>
                                        <% } else { %>
                                            <span class="text-muted" style="font-size:0.8rem;">Completed</span>
                                        <% } %>
                                    </td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table></div>
                    <% } %>
                </div></div>
            </div>
        </div>
    </div>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/js/bootstrap.bundle.min.js"></script>
    <script src="../js/script.js"></script>
</body>
</html>
