package com.food.servlet;

import com.food.dao.CartDAO;
import com.food.dao.MenuDAO;
import com.food.model.CartItem;
import com.food.model.MenuItem;
import com.food.model.User;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/cart/*")
public class CartServlet extends HttpServlet {
    private CartDAO cartDAO = new CartDAO();
    private MenuDAO menuDAO = new MenuDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("user");
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String path = req.getPathInfo();
        if (path == null) path = "/add";

        switch (path) {
            case "/add":
                addToCart(req, resp, user);
                break;
            case "/update":
                updateCart(req, resp);
                break;
            case "/remove":
                removeFromCart(req, resp);
                break;
            case "/clear":
                clearCart(req, resp, user);
                break;
            default:
                resp.sendRedirect(req.getContextPath() + "/user/cart.jsp");
        }
    }

    private void addToCart(HttpServletRequest req, HttpServletResponse resp, User user) throws IOException {
        int menuItemId = Integer.parseInt(req.getParameter("menuItemId"));
        int quantity = 1;
        if (req.getParameter("quantity") != null) {
            quantity = Integer.parseInt(req.getParameter("quantity"));
        }

        MenuItem item = menuDAO.getById(menuItemId);
        if (item == null) {
            resp.sendRedirect(req.getContextPath() + "/user/browse.jsp");
            return;
        }

        CartItem cartItem = new CartItem();
        cartItem.setUserId(user.getId());
        cartItem.setMenuItemId(menuItemId);
        cartItem.setRestaurantId(item.getRestaurantId());
        cartItem.setQuantity(quantity);
        cartItem.setPrice(item.getEffectivePrice());

        cartDAO.add(cartItem);
        resp.sendRedirect(req.getContextPath() + "/user/cart.jsp");
    }

    private void updateCart(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int cartId = Integer.parseInt(req.getParameter("cartId"));
        int quantity = Integer.parseInt(req.getParameter("quantity"));
        if (quantity <= 0) {
            cartDAO.delete(cartId);
        } else {
            cartDAO.updateQuantity(cartId, quantity);
        }
        resp.sendRedirect(req.getContextPath() + "/user/cart.jsp");
    }

    private void removeFromCart(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int cartId = Integer.parseInt(req.getParameter("cartId"));
        cartDAO.delete(cartId);
        resp.sendRedirect(req.getContextPath() + "/user/cart.jsp");
    }

    private void clearCart(HttpServletRequest req, HttpServletResponse resp, User user) throws IOException {
        cartDAO.clearByUser(user.getId());
        resp.sendRedirect(req.getContextPath() + "/user/cart.jsp");
    }
}
