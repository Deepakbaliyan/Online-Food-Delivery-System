package com.food.dao;

import com.food.model.Order;
import com.food.model.OrderItem;
import com.food.util.DBConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class OrderDAO {

    public int create(Order order, List<OrderItem> items) {
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            String sql = "INSERT INTO orders (user_id, restaurant_id, order_number, total_amount, delivery_fee, tax_amount, final_amount, status, payment_method, payment_status, delivery_address, delivery_instructions) VALUES (?,?,?,?,?,?,?,?,?,?,?,?)";
            PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setInt(1, order.getUserId());
            ps.setInt(2, order.getRestaurantId());
            ps.setString(3, order.getOrderNumber());
            ps.setBigDecimal(4, order.getTotalAmount());
            ps.setBigDecimal(5, order.getDeliveryFee());
            ps.setBigDecimal(6, order.getTaxAmount());
            ps.setBigDecimal(7, order.getFinalAmount());
            ps.setString(8, order.getStatus());
            ps.setString(9, order.getPaymentMethod());
            ps.setString(10, order.getPaymentStatus());
            ps.setString(11, order.getDeliveryAddress());
            ps.setString(12, order.getDeliveryInstructions());
            ps.executeUpdate();

            ResultSet rs = ps.getGeneratedKeys();
            int orderId = 0;
            if (rs.next()) orderId = rs.getInt(1);

            String itemSql = "INSERT INTO order_items (order_id, menu_item_id, quantity, price, subtotal, special_instructions) VALUES (?,?,?,?,?,?)";
            PreparedStatement ips = conn.prepareStatement(itemSql);
            for (OrderItem item : items) {
                ips.setInt(1, orderId);
                ips.setInt(2, item.getMenuItemId());
                ips.setInt(3, item.getQuantity());
                ips.setBigDecimal(4, item.getPrice());
                ips.setBigDecimal(5, item.getSubtotal());
                ips.setString(6, item.getSpecialInstructions());
                ips.addBatch();
            }
            ips.executeBatch();

            conn.commit();
            return orderId;
        } catch (SQLException e) {
            e.printStackTrace();
            if (conn != null) try { conn.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
        } finally {
            if (conn != null) try { conn.setAutoCommit(true); conn.close(); } catch (SQLException e) { e.printStackTrace(); }
        }
        return 0;
    }

    public List<Order> getByUser(int userId) {
        List<Order> list = new ArrayList<>();
        String sql = "SELECT o.*, r.name as restaurant_name FROM orders o JOIN restaurants r ON o.restaurant_id=r.id WHERE o.user_id=? ORDER BY o.ordered_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Order o = mapOrder(rs);
                    o.setItems(getItemsByOrder(o.getId()));
                    list.add(o);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Order> getByRestaurant(int restaurantId) {
        List<Order> list = new ArrayList<>();
        String sql = "SELECT o.*, u.name as user_name FROM orders o JOIN users u ON o.user_id=u.id WHERE o.restaurant_id=? ORDER BY o.ordered_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, restaurantId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Order o = mapOrder(rs);
                    o.setUserName(rs.getString("user_name"));
                    o.setItems(getItemsByOrder(o.getId()));
                    list.add(o);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Order> getByDeliveryAgent(int agentId) {
        List<Order> list = new ArrayList<>();
        String sql = "SELECT o.*, u.name as user_name, r.name as restaurant_name, r.address as restaurant_address " +
                     "FROM orders o JOIN deliveries d ON o.id=d.order_id " +
                     "JOIN users u ON o.user_id=u.id " +
                     "JOIN restaurants r ON o.restaurant_id=r.id " +
                     "WHERE d.delivery_agent_id=? ORDER BY o.ordered_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, agentId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Order o = mapOrder(rs);
                    o.setUserName(rs.getString("user_name"));
                    o.setRestaurantName(rs.getString("restaurant_name"));
                    list.add(o);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Order> getPendingForDelivery() {
        List<Order> list = new ArrayList<>();
        String sql = "SELECT o.*, r.name as restaurant_name, r.address as restaurant_address, u.name as user_name, u.phone as user_phone " +
                     "FROM orders o JOIN restaurants r ON o.restaurant_id=r.id " +
                     "JOIN users u ON o.user_id=u.id " +
                     "WHERE o.status='ready' AND o.id NOT IN (SELECT order_id FROM deliveries) " +
                     "ORDER BY o.ordered_at ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Order o = mapOrder(rs);
                    o.setRestaurantName(rs.getString("restaurant_name"));
                    o.setUserName(rs.getString("user_name"));
                    list.add(o);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Order> getAll() {
        List<Order> list = new ArrayList<>();
        String sql = "SELECT o.*, u.name as user_name, r.name as restaurant_name FROM orders o " +
                     "JOIN users u ON o.user_id=u.id " +
                     "JOIN restaurants r ON o.restaurant_id=r.id " +
                     "ORDER BY o.ordered_at DESC";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                Order o = mapOrder(rs);
                o.setUserName(rs.getString("user_name"));
                o.setRestaurantName(rs.getString("restaurant_name"));
                list.add(o);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public Order getById(int id) {
        String sql = "SELECT o.*, u.name as user_name, r.name as restaurant_name FROM orders o " +
                     "JOIN users u ON o.user_id=u.id " +
                     "JOIN restaurants r ON o.restaurant_id=r.id WHERE o.id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Order o = mapOrder(rs);
                    o.setUserName(rs.getString("user_name"));
                    o.setRestaurantName(rs.getString("restaurant_name"));
                    o.setItems(getItemsByOrder(o.getId()));
                    return o;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean updateStatus(int orderId, String status) {
        String sql = "UPDATE orders SET status=? WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, orderId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public List<OrderItem> getItemsByOrder(int orderId) {
        List<OrderItem> list = new ArrayList<>();
        String sql = "SELECT oi.*, m.name as item_name FROM order_items oi JOIN menu_items m ON oi.menu_item_id=m.id WHERE oi.order_id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    OrderItem oi = new OrderItem();
                    oi.setId(rs.getInt("id"));
                    oi.setOrderId(rs.getInt("order_id"));
                    oi.setMenuItemId(rs.getInt("menu_item_id"));
                    oi.setQuantity(rs.getInt("quantity"));
                    oi.setPrice(rs.getBigDecimal("price"));
                    oi.setSubtotal(rs.getBigDecimal("subtotal"));
                    oi.setSpecialInstructions(rs.getString("special_instructions"));
                    oi.setMenuItemName(rs.getString("item_name"));
                    list.add(oi);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public int countByStatus(String status) {
        String sql = "SELECT COUNT(*) FROM orders WHERE status=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    public double getTotalRevenue() {
        String sql = "SELECT COALESCE(SUM(final_amount),0) FROM orders WHERE status IN ('delivered','out_for_delivery')";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) return rs.getDouble(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    private Order mapOrder(ResultSet rs) throws SQLException {
        Order o = new Order();
        o.setId(rs.getInt("id"));
        o.setUserId(rs.getInt("user_id"));
        o.setRestaurantId(rs.getInt("restaurant_id"));
        o.setOrderNumber(rs.getString("order_number"));
        o.setTotalAmount(rs.getBigDecimal("total_amount"));
        o.setDiscountAmount(rs.getBigDecimal("discount_amount"));
        o.setDeliveryFee(rs.getBigDecimal("delivery_fee"));
        o.setTaxAmount(rs.getBigDecimal("tax_amount"));
        o.setFinalAmount(rs.getBigDecimal("final_amount"));
        o.setStatus(rs.getString("status"));
        o.setPaymentMethod(rs.getString("payment_method"));
        o.setPaymentStatus(rs.getString("payment_status"));
        o.setDeliveryAddress(rs.getString("delivery_address"));
        o.setDeliveryInstructions(rs.getString("delivery_instructions"));
        o.setEstimatedDeliveryTime(rs.getTimestamp("estimated_delivery_time"));
        o.setOrderedAt(rs.getTimestamp("ordered_at"));
        o.setUpdatedAt(rs.getTimestamp("updated_at"));
        return o;
    }
}
