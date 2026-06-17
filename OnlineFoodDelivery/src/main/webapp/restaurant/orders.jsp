<%@ page import="com.food.dao.*, com.food.model.*, java.util.*" %>
<%@ page errorPage="../error.jsp" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !user.getRole().equals("restaurant")) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    RestaurantDAO restDAO = new RestaurantDAO();
    Restaurant rest = restDAO.getByUserId(user.getId());
    OrderDAO orderDAO = new OrderDAO();
    UserDAO userDAO = new UserDAO();
    List<Order> orders = new ArrayList<>();
    List<User> deliveryAgents = userDAO.getByRole("delivery");
    if (rest != null) { orders = orderDAO.getByRestaurant(rest.getId()); }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Orders - FoodieExpress</title>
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
    <div class="dashboard-header"><div class="container"><h2><i class="fas fa-shopping-bag"></i> Orders</h2><p>Manage incoming orders and update status</p></div></div>
    <div class="container my-4">
        <div class="card"><div class="card-body">
            <div class="table-container"><table class="table">
                <thead><tr><th>Order #</th><th>Customer</th><th>Items</th><th>Amount</th><th>Payment</th><th>Status</th><th>Action</th></tr></thead>
                <tbody>
                    <% for (Order o : orders) { %>
                    <tr>
                        <td><strong><%= o.getOrderNumber() %></strong></td>
                        <td><%= o.getUserName() %></td>
                        <td>
                            <% for (OrderItem oi : o.getItems()) { %>
                                <div><%= oi.getMenuItemName() %> x<%= oi.getQuantity() %></div>
                            <% } %>
                        </td>
                        <td>&#8377;<%= String.format("%.0f", o.getFinalAmount()) %></td>
                        <td><span class="badge bg-info"><%= o.getPaymentMethod().toUpperCase() %></span></td>
                        <td><span class="status-badge status-<%= o.getStatus() %>"><%= o.getStatus().replace("_"," ") %></span></td>
                        <td>
                            <% if (o.getStatus().equals("pending")) { %>
                                <form action="../order/update-status" method="post" style="display:inline;">
                                    <input type="hidden" name="orderId" value="<%= o.getId() %>">
                                    <input type="hidden" name="status" value="confirmed">
                                    <button class="btn btn-success btn-sm"><i class="fas fa-check"></i> Confirm</button>
                                </form>
                                <form action="../order/update-status" method="post" style="display:inline;">
                                    <input type="hidden" name="orderId" value="<%= o.getId() %>">
                                    <input type="hidden" name="status" value="cancelled">
                                    <button class="btn btn-danger btn-sm" onclick="return confirm('Cancel this order?')"><i class="fas fa-times"></i> Cancel</button>
                                </form>
                            <% } else if (o.getStatus().equals("confirmed")) { %>
                                <form action="../order/update-status" method="post" style="display:inline;">
                                    <input type="hidden" name="orderId" value="<%= o.getId() %>">
                                    <input type="hidden" name="status" value="preparing">
                                    <button class="btn btn-warning btn-sm"><i class="fas fa-fire"></i> Start Preparing</button>
                                </form>
                            <% } else if (o.getStatus().equals("preparing")) { %>
                                <form action="../order/update-status" method="post" style="display:inline;">
                                    <input type="hidden" name="orderId" value="<%= o.getId() %>">
                                    <input type="hidden" name="status" value="ready">
                                    <div class="d-flex gap-1">
                                        <select name="deliveryAgentId" class="form-control" style="width:auto;padding:0.2rem 0.5rem;font-size:0.8rem;">
                                            <option value="">Select Agent</option>
                                            <% for (User agent : deliveryAgents) { %>
                                            <option value="<%= agent.getId() %>"><%= agent.getName() %></option>
                                            <% } %>
                                        </select>
                                        <button class="btn btn-primary btn-sm"><i class="fas fa-check-double"></i> Ready</button>
                                    </div>
                                </form>
                            <% } else { %>
                                <span class="text-muted">No action needed</span>
                            <% } %>
                        </td>
                    </tr>
                    <% } %>
                    <% if (orders.isEmpty()) { %><tr><td colspan="7" class="text-center">No orders received yet</td></tr><% } %>
                </tbody>
            </table></div>
        </div></div>
    </div>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/js/bootstrap.bundle.min.js"></script>
    <script src="../js/script.js"></script>
</body>
</html>
