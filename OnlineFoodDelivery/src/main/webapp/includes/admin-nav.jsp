<nav class="navbar">
    <div class="container">
        <a class="navbar-brand" href="<%= request.getContextPath() %>/"><i class="fas fa-utensils"></i> Foodie<span>Express</span> <span style="font-size:0.6rem;background:var(--primary);padding:2px 10px;border-radius:50px;color:white;">ADMIN</span></a>
        <div>
            <a href="dashboard.jsp" class="nav-link d-inline"><i class="fas fa-tachometer-alt"></i> Dashboard</a>
            <a href="manage-users.jsp" class="nav-link d-inline"><i class="fas fa-users"></i> Users</a>
            <a href="manage-restaurants.jsp" class="nav-link d-inline"><i class="fas fa-store"></i> Restaurants</a>
            <a href="manage-delivery.jsp" class="nav-link d-inline"><i class="fas fa-motorcycle"></i> Delivery</a>
            <a href="../auth/logout" class="btn btn-outline btn-sm"><i class="fas fa-sign-out-alt"></i> Logout</a>
        </div>
    </div>
</nav>
