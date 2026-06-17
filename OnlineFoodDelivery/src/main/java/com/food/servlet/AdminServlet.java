package com.food.servlet;

import com.food.dao.*;
import com.food.model.*;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/admin/*")
public class AdminServlet extends HttpServlet {
    private UserDAO userDAO = new UserDAO();
    private RestaurantDAO restaurantDAO = new RestaurantDAO();
    private OrderDAO orderDAO = new OrderDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("user");
        if (user == null || !user.getRole().equals("admin")) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String path = req.getPathInfo();
        if (path == null) path = "/";

        switch (path) {
            case "/update-user-status":
                updateUserStatus(req, resp);
                break;
            case "/update-restaurant-status":
                updateRestaurantStatus(req, resp);
                break;
            case "/delete-user":
                deleteUser(req, resp);
                break;
            default:
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard.jsp");
        }
    }

    private void updateUserStatus(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int userId = Integer.parseInt(req.getParameter("userId"));
        String status = req.getParameter("status");
        User u = userDAO.getById(userId);
        if (u != null) {
            u.setStatus(status);
            userDAO.update(u);
        }
        resp.sendRedirect(req.getContextPath() + "/admin/manage-users.jsp");
    }

    private void updateRestaurantStatus(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int restId = Integer.parseInt(req.getParameter("restId"));
        String status = req.getParameter("status");
        restaurantDAO.updateStatus(restId, status);
        resp.sendRedirect(req.getContextPath() + "/admin/manage-restaurants.jsp");
    }

    private void deleteUser(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int userId = Integer.parseInt(req.getParameter("userId"));
        userDAO.delete(userId);
        resp.sendRedirect(req.getContextPath() + "/admin/manage-users.jsp");
    }
}
