<%@ page import="com.food.dao.*, com.food.model.*, java.util.*" %>
<%@ page errorPage="../error.jsp" %>
<%
    User admin = (User) session.getAttribute("user");
    if (admin == null || !admin.getRole().equals("admin")) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    DeliveryDAO deliveryDAO = new DeliveryDAO();
    List<Delivery> deliveries = deliveryDAO.getAll();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Deliveries - FoodieExpress</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="../css/style.css">
</head>
<body>
    <%@ include file="../includes/admin-nav.jsp" %>
    <div class="dashboard-header"><div class="container"><h2><i class="fas fa-motorcycle"></i> Manage Deliveries</h2><p>Track all delivery operations</p></div></div>
    <div class="container my-4">
        <div class="card"><div class="card-body">
            <div class="table-container"><table class="table">
                <thead><tr><th>Order #</th><th>Customer</th><th>Restaurant</th><th>Agent</th><th>Status</th><th>Pickup</th><th>Delivered</th></tr></thead>
                <tbody>
                    <% for (Delivery d : deliveries) { %>
                    <tr>
                        <td><strong><%= d.getOrderNumber() %></strong></td>
                        <td><%= d.getCustomerName() %></td>
                        <td><%= d.getRestaurantName() %></td>
                        <td><%= d.getAgentName() != null ? d.getAgentName() : "Not assigned" %></td>
                        <td><span class="status-badge status-<%= d.getStatus() %>"><%= d.getStatus().replace("_"," ") %></span></td>
                        <td><%= d.getPickupTime() != null ? new java.text.SimpleDateFormat("dd MMM HH:mm").format(d.getPickupTime()) : "-" %></td>
                        <td><%= d.getDeliveredTime() != null ? new java.text.SimpleDateFormat("dd MMM HH:mm").format(d.getDeliveredTime()) : "-" %></td>
                    </tr>
                    <% } %>
                    <% if (deliveries.isEmpty()) { %><tr><td colspan="7" class="text-center">No deliveries yet</td></tr><% } %>
                </tbody>
            </table></div>
        </div></div>
    </div>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/js/bootstrap.bundle.min.js"></script>
    <script src="../js/script.js"></script>
</body>
</html>
