package com.food.servlet;

import com.food.dao.*;
import com.food.model.*;
import java.io.IOException;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/order/*")
public class OrderServlet extends HttpServlet {
    private CartDAO cartDAO = new CartDAO();
    private OrderDAO orderDAO = new OrderDAO();
    private UserDAO userDAO = new UserDAO();
    private DeliveryDAO deliveryDAO = new DeliveryDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("user");
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String path = req.getPathInfo();
        if (path == null) path = "/place";

        switch (path) {
            case "/place":
                placeOrder(req, resp, user);
                break;
            case "/update-status":
                updateOrderStatus(req, resp);
                break;
            default:
                resp.sendRedirect(req.getContextPath() + "/user/orders.jsp");
        }
    }

    private void placeOrder(HttpServletRequest req, HttpServletResponse resp, User user) throws IOException {
        List<CartItem> cartItems = cartDAO.getByUser(user.getId());
        if (cartItems.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/user/cart.jsp");
            return;
        }

        int restaurantId = cartItems.get(0).getRestaurantId();
        RestaurantDAO restDAO = new RestaurantDAO();
        Restaurant restaurant = restDAO.getById(restaurantId);

        BigDecimal totalAmount = BigDecimal.ZERO;
        for (CartItem ci : cartItems) {
            totalAmount = totalAmount.add(ci.getPrice().multiply(new BigDecimal(ci.getQuantity())));
        }

        BigDecimal deliveryFee = restaurant != null ? restaurant.getDeliveryFee() : BigDecimal.ZERO;
        BigDecimal taxAmount = totalAmount.multiply(new BigDecimal("0.10")).setScale(2, RoundingMode.HALF_UP);
        BigDecimal finalAmount = totalAmount.add(deliveryFee).add(taxAmount);

        String orderNumber = "ORD-" + LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyyMMddHHmmss"));

        Order order = new Order();
        order.setUserId(user.getId());
        order.setRestaurantId(restaurantId);
        order.setOrderNumber(orderNumber);
        order.setTotalAmount(totalAmount);
        order.setDiscountAmount(BigDecimal.ZERO);
        order.setDeliveryFee(deliveryFee);
        order.setTaxAmount(taxAmount);
        order.setFinalAmount(finalAmount);
        order.setStatus("pending");
        order.setPaymentMethod(req.getParameter("paymentMethod") != null ? req.getParameter("paymentMethod") : "cod");
        order.setPaymentStatus("pending");
        order.setDeliveryAddress(user.getAddress());
        order.setDeliveryInstructions(req.getParameter("deliveryInstructions"));

        List<OrderItem> orderItems = new ArrayList<>();
        for (CartItem ci : cartItems) {
            OrderItem oi = new OrderItem();
            oi.setMenuItemId(ci.getMenuItemId());
            oi.setQuantity(ci.getQuantity());
            oi.setPrice(ci.getPrice());
            oi.setSubtotal(ci.getPrice().multiply(new BigDecimal(ci.getQuantity())));
            orderItems.add(oi);
        }

        int orderId = orderDAO.create(order, orderItems);
        if (orderId > 0) {
            cartDAO.clearByUser(user.getId());
            req.getSession().setAttribute("success", "Order placed successfully! Order #" + orderNumber);
            resp.sendRedirect(req.getContextPath() + "/user/orders.jsp");
        } else {
            req.getSession().setAttribute("error", "Failed to place order.");
            resp.sendRedirect(req.getContextPath() + "/user/checkout.jsp");
        }
    }

    private void updateOrderStatus(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int orderId = Integer.parseInt(req.getParameter("orderId"));
        String status = req.getParameter("status");

        orderDAO.updateStatus(orderId, status);

        if ("ready".equals(status)) {
            String agentId = req.getParameter("deliveryAgentId");
            if (agentId != null && !agentId.isEmpty()) {
                deliveryDAO.assign(orderId, Integer.parseInt(agentId));
            }
        }

        String referer = req.getHeader("Referer");
        resp.sendRedirect(referer != null ? referer : req.getContextPath());
    }
}
