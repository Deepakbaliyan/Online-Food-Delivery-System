package com.food.servlet;

import com.food.dao.MenuDAO;
import com.food.dao.RestaurantDAO;
import com.food.model.MenuItem;
import com.food.model.User;
import java.io.IOException;
import java.math.BigDecimal;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/restaurant/*")
public class RestaurantServlet extends HttpServlet {
    private MenuDAO menuDAO = new MenuDAO();
    private RestaurantDAO restaurantDAO = new RestaurantDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("user");
        if (user == null || !user.getRole().equals("restaurant")) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String path = req.getPathInfo();
        if (path == null) path = "/";

        switch (path) {
            case "/add-item":
                addMenuItem(req, resp, user);
                break;
            case "/update-item":
                updateMenuItem(req, resp);
                break;
            case "/delete-item":
                deleteMenuItem(req, resp);
                break;
            case "/update-profile":
                updateProfile(req, resp, user);
                break;
            default:
                resp.sendRedirect(req.getContextPath() + "/restaurant/dashboard.jsp");
        }
    }

    private void addMenuItem(HttpServletRequest req, HttpServletResponse resp, User user) throws IOException {
        com.food.model.Restaurant rest = restaurantDAO.getByUserId(user.getId());
        if (rest == null) {
            resp.sendRedirect(req.getContextPath() + "/restaurant/dashboard.jsp");
            return;
        }

        MenuItem item = new MenuItem();
        item.setRestaurantId(rest.getId());
        item.setName(req.getParameter("name"));
        item.setDescription(req.getParameter("description"));
        item.setPrice(new BigDecimal(req.getParameter("price")));
        if (req.getParameter("discountPrice") != null && !req.getParameter("discountPrice").isEmpty()) {
            item.setDiscountPrice(new BigDecimal(req.getParameter("discountPrice")));
        }
        item.setVegetarian("on".equals(req.getParameter("isVegetarian")) || "true".equals(req.getParameter("isVegetarian")));
        item.setPreparationTime(Integer.parseInt(req.getParameter("preparationTime")));

        menuDAO.save(item);
        resp.sendRedirect(req.getContextPath() + "/restaurant/menu.jsp");
    }

    private void updateMenuItem(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int itemId = Integer.parseInt(req.getParameter("itemId"));
        MenuItem item = menuDAO.getById(itemId);
        if (item != null) {
            item.setName(req.getParameter("name"));
            item.setDescription(req.getParameter("description"));
            item.setPrice(new BigDecimal(req.getParameter("price")));
            if (req.getParameter("discountPrice") != null && !req.getParameter("discountPrice").isEmpty()) {
                item.setDiscountPrice(new BigDecimal(req.getParameter("discountPrice")));
            } else {
                item.setDiscountPrice(null);
            }
            item.setAvailable("on".equals(req.getParameter("isAvailable")) || "true".equals(req.getParameter("isAvailable")));
            item.setVegetarian("on".equals(req.getParameter("isVegetarian")) || "true".equals(req.getParameter("isVegetarian")));
            item.setPreparationTime(Integer.parseInt(req.getParameter("preparationTime")));
            menuDAO.update(item);
        }
        resp.sendRedirect(req.getContextPath() + "/restaurant/menu.jsp");
    }

    private void deleteMenuItem(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int itemId = Integer.parseInt(req.getParameter("itemId"));
        menuDAO.delete(itemId);
        resp.sendRedirect(req.getContextPath() + "/restaurant/menu.jsp");
    }

    private void updateProfile(HttpServletRequest req, HttpServletResponse resp, User user) throws IOException {
        com.food.model.Restaurant rest = restaurantDAO.getByUserId(user.getId());
        if (rest != null) {
            rest.setName(req.getParameter("name"));
            rest.setDescription(req.getParameter("description"));
            rest.setCuisine(req.getParameter("cuisine"));
            rest.setPhone(req.getParameter("phone"));
            rest.setAddress(req.getParameter("address"));
            rest.setCity(req.getParameter("city"));
            rest.setDeliveryFee(new BigDecimal(req.getParameter("deliveryFee")));
            rest.setMinOrder(new BigDecimal(req.getParameter("minOrder")));
            rest.setDeliveryTime(req.getParameter("deliveryTime"));
            restaurantDAO.update(rest);
        }
        resp.sendRedirect(req.getContextPath() + "/restaurant/dashboard.jsp");
    }
}
