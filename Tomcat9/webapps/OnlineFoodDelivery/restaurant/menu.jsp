<%@ page import="com.food.dao.*, com.food.model.*, java.util.*" %>
<%@ page errorPage="../error.jsp" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !user.getRole().equals("restaurant")) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    RestaurantDAO restDAO = new RestaurantDAO();
    Restaurant rest = restDAO.getByUserId(user.getId());
    MenuDAO menuDAO = new MenuDAO();
    List<MenuItem> menuItems = new ArrayList<>();
    if (rest != null) { menuItems = menuDAO.getByRestaurant(rest.getId()); }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Menu Management - FoodieExpress</title>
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
    <div class="dashboard-header"><div class="container"><h2><i class="fas fa-book"></i> Menu Management</h2><p>Add, edit, or remove menu items</p></div></div>
    <div class="container my-4">
        <div class="row g-4">
            <div class="col-lg-4">
                <div class="card"><div class="card-body">
                    <h5 class="fw-bold mb-3"><i class="fas fa-plus text-primary"></i> Add Menu Item</h5>
                    <form action="../restaurant/add-item" method="post">
                        <div class="form-group"><label class="form-label">Item Name *</label><input type="text" name="name" class="form-control" required></div>
                        <div class="form-group"><label class="form-label">Description</label><textarea name="description" class="form-control" rows="2"></textarea></div>
                        <div class="row">
                            <div class="col-6 form-group"><label class="form-label">Price (&#8377;) *</label><input type="number" step="0.01" name="price" class="form-control" required></div>
                            <div class="col-6 form-group"><label class="form-label">Disc. Price</label><input type="number" step="0.01" name="discountPrice" class="form-control"></div>
                        </div>
                        <div class="row">
                            <div class="col-6 form-group"><label class="form-label">Prep Time (min)</label><input type="number" name="preparationTime" class="form-control" value="15"></div>
                            <div class="col-6 form-group"><label class="form-label">&nbsp;</label>
                                <div class="form-check"><input type="checkbox" name="isVegetarian" class="form-check-input" id="vegCheck"> <label class="form-check-label" for="vegCheck">Vegetarian</label></div>
                            </div>
                        </div>
                        <button type="submit" class="btn btn-primary btn-block"><i class="fas fa-plus"></i> Add Item</button>
                    </form>
                </div></div>
            </div>
            <div class="col-lg-8">
                <div class="card"><div class="card-body">
                    <h5 class="fw-bold mb-3"><i class="fas fa-list text-primary"></i> Menu Items (<%= menuItems.size() %>)</h5>
                    <div class="table-container"><table class="table">
                        <thead><tr><th>Item</th><th>Price</th><th>Discount</th><th>Type</th><th>Available</th><th>Actions</th></tr></thead>
                        <tbody>
                            <% for (MenuItem m : menuItems) { %>
                            <tr>
                                <td><strong><%= m.getName() %></strong></td>
                                <td>&#8377;<%= String.format("%.0f", m.getPrice()) %></td>
                                <td><%= m.getDiscountPrice() != null ? "&#8377;"+String.format("%.0f", m.getDiscountPrice()) : "-" %></td>
                                <td><%= m.isVegetarian() ? "<span class='veg-badge'><i class='fas fa-circle'></i> Veg</span>" : "<span class='non-veg-badge'><i class='fas fa-circle'></i> Non-Veg</span>" %></td>
                                <td><span class="status-badge status-<%= m.isAvailable() ? "active" : "inactive" %>"><%= m.isAvailable() ? "Yes" : "No" %></span></td>
                                <td>
                                    <form action="../restaurant/delete-item" method="post" style="display:inline;" onsubmit="return confirm('Delete this item?')">
                                        <input type="hidden" name="itemId" value="<%= m.getId() %>">
                                        <button class="btn btn-danger btn-sm"><i class="fas fa-trash"></i></button>
                                    </form>
                                </td>
                            </tr>
                            <% } %>
                            <% if (menuItems.isEmpty()) { %><tr><td colspan="6" class="text-center">No menu items yet. Add your first item!</td></tr><% } %>
                        </tbody>
                    </table></div>
                </div></div>
            </div>
        </div>
    </div>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/js/bootstrap.bundle.min.js"></script>
    <script src="../js/script.js"></script>
</body>
</html>
