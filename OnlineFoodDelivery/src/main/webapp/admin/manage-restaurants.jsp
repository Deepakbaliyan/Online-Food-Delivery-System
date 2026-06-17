<%@ page import="com.food.dao.*, com.food.model.*, java.util.*" %>
<%@ page errorPage="../error.jsp" %>
<%
    User admin = (User) session.getAttribute("user");
    if (admin == null || !admin.getRole().equals("admin")) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    RestaurantDAO restDAO = new RestaurantDAO();
    List<Restaurant> restaurants = restDAO.getAll();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Restaurants - FoodieExpress</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="../css/style.css">
</head>
<body>
    <%@ include file="../includes/admin-nav.jsp" %>
    <div class="dashboard-header"><div class="container"><h2><i class="fas fa-store"></i> Manage Restaurants</h2><p>Approve/reject restaurant registrations</p></div></div>
    <div class="container my-4">
        <div class="card"><div class="card-body">
            <div class="table-container"><table class="table">
                <thead><tr><th>Name</th><th>Cuisine</th><th>Rating</th><th>Status</th><th>Delivery Fee</th><th>Min Order</th><th>Actions</th></tr></thead>
                <tbody>
                    <% for (Restaurant r : restaurants) { %>
                    <tr>
                        <td><strong><%= r.getName() %></strong></td>
                        <td><%= r.getCuisine() %></td>
                        <td><i class="fas fa-star text-warning"></i> <%= r.getRating() %></td>
                        <td><span class="status-badge status-<%= r.getStatus() %>"><%= r.getStatus() %></span></td>
                        <td>&#8377;<%= r.getDeliveryFee() %></td>
                        <td>&#8377;<%= r.getMinOrder() %></td>
                        <td>
                            <form action="../admin/update-restaurant-status" method="post" style="display:inline;">
                                <input type="hidden" name="restId" value="<%= r.getId() %>">
                                <select name="status" class="form-control d-inline" style="width:auto;display:inline!important;padding:0.2rem 0.5rem;" onchange="this.form.submit()">
                                    <option value="pending" <%= r.getStatus().equals("pending") ? "selected" : "" %>>Pending</option>
                                    <option value="approved" <%= r.getStatus().equals("approved") ? "selected" : "" %>>Approved</option>
                                    <option value="rejected" <%= r.getStatus().equals("rejected") ? "selected" : "" %>>Rejected</option>
                                </select>
                            </form>
                        </td>
                    </tr>
                    <% } %>
                </tbody>
            </table></div>
        </div></div>
    </div>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/js/bootstrap.bundle.min.js"></script>
    <script src="../js/script.js"></script>
</body>
</html>
