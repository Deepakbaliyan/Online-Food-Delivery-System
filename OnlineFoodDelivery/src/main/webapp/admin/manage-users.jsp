<%@ page import="com.food.dao.*, com.food.model.*, java.util.*" %>
<%@ page errorPage="../error.jsp" %>
<%
    User admin = (User) session.getAttribute("user");
    if (admin == null || !admin.getRole().equals("admin")) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    UserDAO userDAO = new UserDAO();
    List<User> allUsers = userDAO.getAll();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Users - FoodieExpress</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="../css/style.css">
</head>
<body>
    <%@ include file="../includes/admin-nav.jsp" %>
    <div class="dashboard-header"><div class="container"><h2><i class="fas fa-users"></i> Manage Users</h2><p>View and manage all platform users</p></div></div>
    <div class="container my-4">
        <div class="card"><div class="card-body">
            <div class="table-container"><table class="table">
                <thead><tr><th>ID</th><th>Name</th><th>Email</th><th>Phone</th><th>Role</th><th>Status</th><th>Joined</th><th>Actions</th></tr></thead>
                <tbody>
                    <% for (User u : allUsers) { %>
                    <tr>
                        <td>#<%= u.getId() %></td>
                        <td><strong><%= u.getName() %></strong></td>
                        <td><%= u.getEmail() %></td>
                        <td><%= u.getPhone() != null ? u.getPhone() : "-" %></td>
                        <td><span class="badge bg-secondary"><%= u.getRole() %></span></td>
                        <td><span class="status-badge status-<%= u.getStatus() %>"><%= u.getStatus() %></span></td>
                        <td><%= u.getCreatedAt() != null ? new java.text.SimpleDateFormat("dd MMM yyyy").format(u.getCreatedAt()) : "-" %></td>
                        <td>
                            <form action="../admin/update-user-status" method="post" style="display:inline;">
                                <input type="hidden" name="userId" value="<%= u.getId() %>">
                                <select name="status" class="form-control d-inline" style="width:auto;display:inline!important;padding:0.2rem 0.5rem;" onchange="this.form.submit()">
                                    <option value="active" <%= u.getStatus().equals("active") ? "selected" : "" %>>Active</option>
                                    <option value="inactive" <%= u.getStatus().equals("inactive") ? "selected" : "" %>>Inactive</option>
                                    <option value="suspended" <%= u.getStatus().equals("suspended") ? "selected" : "" %>>Suspended</option>
                                </select>
                            </form>
                            <form action="../admin/delete-user" method="post" style="display:inline;" onsubmit="return confirm('Delete this user?')">
                                <input type="hidden" name="userId" value="<%= u.getId() %>">
                                <button type="submit" class="btn btn-danger btn-sm"><i class="fas fa-trash"></i></button>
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
