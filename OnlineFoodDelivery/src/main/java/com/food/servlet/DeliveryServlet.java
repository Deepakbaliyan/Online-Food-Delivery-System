package com.food.servlet;

import com.food.dao.DeliveryDAO;
import com.food.dao.OrderDAO;
import com.food.model.User;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/delivery/*")
public class DeliveryServlet extends HttpServlet {
    private DeliveryDAO deliveryDAO = new DeliveryDAO();
    private OrderDAO orderDAO = new OrderDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("user");
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String path = req.getPathInfo();
        if (path == null) path = "/";

        switch (path) {
            case "/accept":
                acceptDelivery(req, resp);
                break;
            case "/pickup":
                pickupDelivery(req, resp);
                break;
            case "/deliver":
                completeDelivery(req, resp);
                break;
            default:
                resp.sendRedirect(req.getContextPath() + "/delivery/dashboard.jsp");
        }
    }

    private void acceptDelivery(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int deliveryId = Integer.parseInt(req.getParameter("deliveryId"));
        deliveryDAO.updateStatus(deliveryId, "assigned");
        resp.sendRedirect(req.getContextPath() + "/delivery/dashboard.jsp");
    }

    private void pickupDelivery(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int deliveryId = Integer.parseInt(req.getParameter("deliveryId"));
        deliveryDAO.pickup(deliveryId);
        String referer = req.getHeader("Referer");
        resp.sendRedirect(referer != null ? referer : req.getContextPath() + "/delivery/dashboard.jsp");
    }

    private void completeDelivery(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int deliveryId = Integer.parseInt(req.getParameter("deliveryId"));
        deliveryDAO.deliver(deliveryId);
        String referer = req.getHeader("Referer");
        resp.sendRedirect(referer != null ? referer : req.getContextPath() + "/delivery/dashboard.jsp");
    }
}
