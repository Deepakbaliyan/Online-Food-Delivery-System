<%@ page import="com.food.dao.*, com.food.model.*, java.util.*" %>
<%@ page errorPage="../error.jsp" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    CartDAO cartDAO = new CartDAO();
    List<CartItem> cartItems = cartDAO.getByUser(user.getId());
    int cartCount = 0;
    double subtotal = 0;
    String restaurantName = "";
    Integer restaurantId = null;
    RestaurantDAO restDAO = new RestaurantDAO();
    for (CartItem ci : cartItems) {
        cartCount += ci.getQuantity();
        subtotal += ci.getSubtotal().doubleValue();
        if (restaurantId == null) {
            restaurantId = ci.getRestaurantId();
            if (restaurantId != null) {
                Restaurant r = restDAO.getById(restaurantId);
                if (r != null) restaurantName = r.getName();
            }
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Cart - FoodieExpress</title>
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
                <a href="orders.jsp" class="nav-link d-inline"><i class="fas fa-shopping-bag"></i> Orders</a>
                <a href="cart.jsp" class="nav-link d-inline active"><i class="fas fa-shopping-cart"></i> Cart <% if (cartCount > 0) { %><span class="badge bg-primary" style="font-size:0.65rem;"><%= cartCount %></span><% } %></a>
                <a href="../auth/logout" class="btn btn-outline btn-sm"><i class="fas fa-sign-out-alt"></i> Logout</a>
            </div>
        </div>
    </nav>

    <div class="dashboard-header"><div class="container"><h2><i class="fas fa-shopping-cart"></i> Your Cart</h2><p><%= cartItems.size() %> item<%= cartItems.size() != 1 ? "s" : "" %> in your cart</p></div></div>
    <div class="container my-4">
        <% if (session.getAttribute("success") != null) { %><div class="alert alert-success"><%= session.getAttribute("success") %><% session.removeAttribute("success"); %></div><% } %>
        <% if (session.getAttribute("error") != null) { %><div class="alert alert-danger"><%= session.getAttribute("error") %><% session.removeAttribute("error"); %></div><% } %>

        <% if (cartItems.isEmpty()) { %>
            <div class="empty-state"><i class="fas fa-shopping-cart"></i><h5>Your cart is empty</h5><p>Browse restaurants to add items to your cart</p><a href="browse.jsp" class="btn btn-primary btn-lg"><i class="fas fa-utensils"></i> Browse Restaurants</a></div>
        <% } else { %>
            <div class="row">
                <div class="col-lg-8">
                    <div class="card"><div class="card-body">
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <h5 class="fw-bold mb-0"><i class="fas fa-store text-primary"></i> <%= restaurantName %></h5>
                            <form action="../cart/clear" method="post"><button type="submit" class="btn btn-danger btn-sm"><i class="fas fa-trash"></i> Clear Cart</button></form>
                        </div>
                        <% for (CartItem ci : cartItems) { %>
                        <div class="menu-item-card">
                            <div style="width:80px;height:80px;border-radius:var(--radius-sm);background:linear-gradient(135deg,#e0e0e0,#f5f5f5);display:flex;align-items:center;justify-content:center;font-size:2rem;color:#bbb;"><i class="fas fa-<%= ci.isVegetarian() ? "leaf" : "drumstick-bite" %>"></i></div>
                            <div class="menu-item-details">
                                <h6><%= ci.isVegetarian() ? "<span class='veg-badge'><i class='fas fa-circle'></i></span>" : "<span class='non-veg-badge'><i class='fas fa-circle'></i></span>" %> <%= ci.getMenuItemName() %></h6>
                                <p class="menu-item-price mb-1">&#8377;<%= String.format("%.0f", ci.getPrice()) %></p>
                                <div class="d-flex justify-content-between align-items-center">
                                    <form action="../cart/update" method="post" class="d-flex align-items-center gap-2">
                                        <input type="hidden" name="cartId" value="<%= ci.getId() %>">
                                        <div class="d-flex align-items-center border rounded" style="width:fit-content;">
                                            <button type="submit" name="quantity" value="<%= ci.getQuantity() - 1 %>" class="btn btn-sm btn-light border-0" <%= ci.getQuantity() <= 1 ? "onclick=\"this.form.submit()\"" : "" %>><i class="fas fa-minus"></i></button>
                                            <span class="px-3 fw-bold"><%= ci.getQuantity() %></span>
                                            <button type="submit" name="quantity" value="<%= ci.getQuantity() + 1 %>" class="btn btn-sm btn-light border-0"><i class="fas fa-plus"></i></button>
                                        </div>
                                    </form>
                                    <div class="d-flex align-items-center gap-2">
                                        <strong>&#8377;<%= String.format("%.0f", ci.getSubtotal()) %></strong>
                                        <form action="../cart/remove" method="post" style="display:inline;">
                                            <input type="hidden" name="cartId" value="<%= ci.getId() %>">
                                            <button type="submit" class="btn btn-danger btn-sm"><i class="fas fa-times"></i></button>
                                        </form>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <% } %>
                    </div></div>
                </div>
                <div class="col-lg-4">
                    <div class="card"><div class="card-body">
                        <h5 class="fw-bold mb-3"><i class="fas fa-receipt text-primary"></i> Order Summary</h5>
                        <div class="d-flex justify-content-between mb-2"><span>Subtotal</span><strong>&#8377;<%= String.format("%.0f", subtotal) %></strong></div>
                        <div class="d-flex justify-content-between mb-2"><span>Delivery Fee</span><strong class="text-success">FREE</strong></div>
                        <div class="d-flex justify-content-between mb-2"><span>Tax (10%)</span><strong>&#8377;<%= String.format("%.0f", subtotal * 0.10) %></strong></div>
                        <hr>
                        <div class="d-flex justify-content-between mb-3"><span class="fw-bold fs-5">Total</span><strong class="fs-5 text-primary">&#8377;<%= String.format("%.0f", subtotal + subtotal * 0.10) %></strong></div>
                        <a href="checkout.jsp" class="btn btn-primary btn-block btn-lg"><i class="fas fa-credit-card"></i> Proceed to Checkout</a>
                        <a href="browse.jsp" class="btn btn-outline btn-block mt-2"><i class="fas fa-plus"></i> Add More Items</a>
                    </div></div>
                </div>
            </div>
        <% } %>
    </div>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/js/bootstrap.bundle.min.js"></script>
    <script src="../js/script.js"></script>
</body>
</html>
