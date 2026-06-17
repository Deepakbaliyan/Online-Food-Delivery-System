<%@ page import="com.food.dao.*, com.food.model.*, java.util.*" %>
<%@ page errorPage="../error.jsp" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    CartDAO cartDAO = new CartDAO();
    List<CartItem> cartItems = cartDAO.getByUser(user.getId());
    if (cartItems.isEmpty()) { response.sendRedirect("cart.jsp"); return; }
    double subtotal = 0;
    for (CartItem ci : cartItems) subtotal += ci.getSubtotal().doubleValue();
    double tax = subtotal * 0.10;
    double total = subtotal + tax;
    String restaurantName = cartItems.get(0).getRestaurantName();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Checkout - FoodieExpress</title>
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
                <a href="cart.jsp" class="nav-link d-inline"><i class="fas fa-shopping-cart"></i> Cart</a>
                <a href="../auth/logout" class="btn btn-outline btn-sm"><i class="fas fa-sign-out-alt"></i> Logout</a>
            </div>
        </div>
    </nav>

    <div class="dashboard-header"><div class="container"><h2><i class="fas fa-credit-card"></i> Checkout</h2><p>Review your order and confirm</p></div></div>
    <div class="container my-4">
        <div class="row g-4">
            <div class="col-lg-8">
                <div class="card mb-3"><div class="card-body">
                    <h5 class="fw-bold mb-3"><i class="fas fa-map-marker-alt text-primary"></i> Delivery Address</h5>
                    <p class="mb-0"><%= user.getAddress() != null ? user.getAddress() : "No address set. Please update your profile." %></p>
                    <small class="text-muted"><%= user.getName() %> - <%= user.getPhone() != null ? user.getPhone() : "No phone" %></small>
                </div></div>

                <div class="card"><div class="card-body">
                    <h5 class="fw-bold mb-3"><i class="fas fa-store text-primary"></i> Order from <%= restaurantName %></h5>
                    <% for (CartItem ci : cartItems) { %>
                    <div class="d-flex justify-content-between align-items-center py-2 border-bottom">
                        <div><strong><%= ci.getMenuItemName() %></strong> x<%= ci.getQuantity() %></div>
                        <span>&#8377;<%= String.format("%.0f", ci.getSubtotal()) %></span>
                    </div>
                    <% } %>
                </div></div>

                <div class="card mt-3"><div class="card-body">
                    <h5 class="fw-bold mb-3"><i class="fas fa-credit-card text-primary"></i> Payment Method</h5>
                    <div class="d-flex gap-2 flex-wrap">
                        <div class="form-check form-check-inline">
                            <input class="form-check-input" type="radio" name="paymentMethod" id="payCOD" value="cod" form="orderForm" checked>
                            <label class="form-check-label" for="payCOD">Cash on Delivery</label>
                        </div>
                        <div class="form-check form-check-inline">
                            <input class="form-check-input" type="radio" name="paymentMethod" id="payCard" value="card" form="orderForm">
                            <label class="form-check-label" for="payCard">Debit/Credit Card</label>
                        </div>
                        <div class="form-check form-check-inline">
                            <input class="form-check-input" type="radio" name="paymentMethod" id="payUPI" value="upi" form="orderForm">
                            <label class="form-check-label" for="payUPI">UPI</label>
                        </div>
                        <div class="form-check form-check-inline">
                            <input class="form-check-input" type="radio" name="paymentMethod" id="payWallet" value="wallet" form="orderForm">
                            <label class="form-check-label" for="payWallet">Wallet</label>
                        </div>
                    </div>
                    <div class="form-group mt-3">
                        <label class="form-label">Delivery Instructions (optional)</label>
                        <textarea name="deliveryInstructions" form="orderForm" class="form-control" placeholder="Any special instructions for delivery..." rows="2"></textarea>
                    </div>
                </div></div>
            </div>
            <div class="col-lg-4">
                <div class="card"><div class="card-body">
                    <h5 class="fw-bold mb-3"><i class="fas fa-receipt text-primary"></i> Order Summary</h5>
                    <div class="d-flex justify-content-between mb-2"><span>Items Total</span><strong>&#8377;<%= String.format("%.0f", subtotal) %></strong></div>
                    <div class="d-flex justify-content-between mb-2"><span>Delivery Fee</span><span class="text-success fw-bold">FREE</span></div>
                    <div class="d-flex justify-content-between mb-2"><span>Tax (10%)</span><strong>&#8377;<%= String.format("%.0f", tax) %></strong></div>
                    <hr>
                    <div class="d-flex justify-content-between mb-3"><span class="fw-bold fs-5">Total</span><strong class="fs-5 text-primary">&#8377;<%= String.format("%.0f", total) %></strong></div>
                    <form id="orderForm" action="../order/place" method="post">
                        <button type="submit" class="btn btn-primary btn-block btn-lg"><i class="fas fa-check-circle"></i> Place Order - &#8377;<%= String.format("%.0f", total) %></button>
                    </form>
                    <a href="cart.jsp" class="btn btn-outline btn-block mt-2"><i class="fas fa-arrow-left"></i> Back to Cart</a>
                </div></div>
            </div>
        </div>
    </div>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/js/bootstrap.bundle.min.js"></script>
    <script src="../js/script.js"></script>
</body>
</html>
