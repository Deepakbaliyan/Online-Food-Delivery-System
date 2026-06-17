package com.food.dao;

import com.food.model.Delivery;
import com.food.util.DBConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class DeliveryDAO {

    public boolean assign(int orderId, int agentId) {
        String sql = "INSERT INTO deliveries (order_id, delivery_agent_id, status) VALUES (?,?,?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            ps.setInt(2, agentId);
            ps.setString(3, "assigned");
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean updateStatus(int deliveryId, String status) {
        String sql = "UPDATE deliveries SET status=? WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, deliveryId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean pickup(int deliveryId) {
        String sql = "UPDATE deliveries SET status='picked_up', pickup_time=NOW() WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, deliveryId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean deliver(int deliveryId) {
        String sql = "UPDATE deliveries SET status='delivered', delivered_time=NOW() WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, deliveryId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public List<Delivery> getByAgent(int agentId) {
        List<Delivery> list = new ArrayList<>();
        String sql = "SELECT d.*, o.order_number, u.name as customer_name, u.address as customer_address, u.phone as customer_phone, " +
                     "r.name as restaurant_name, r.address as restaurant_address " +
                     "FROM deliveries d JOIN orders o ON d.order_id=o.id " +
                     "JOIN users u ON o.user_id=u.id " +
                     "JOIN restaurants r ON o.restaurant_id=r.id " +
                     "WHERE d.delivery_agent_id=? ORDER BY d.created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, agentId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapDelivery(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Delivery> getAll() {
        List<Delivery> list = new ArrayList<>();
        String sql = "SELECT d.*, o.order_number, u.name as customer_name, u.address as customer_address, u.phone as customer_phone, " +
                     "r.name as restaurant_name, r.address as restaurant_address, ag.name as agent_name, ag.phone as agent_phone " +
                     "FROM deliveries d JOIN orders o ON d.order_id=o.id " +
                     "JOIN users u ON o.user_id=u.id " +
                     "JOIN restaurants r ON o.restaurant_id=r.id " +
                     "LEFT JOIN users ag ON d.delivery_agent_id=ag.id " +
                     "ORDER BY d.created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) list.add(mapDelivery(rs));
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public Delivery getByOrderId(int orderId) {
        String sql = "SELECT d.*, o.order_number, u.name as customer_name, u.address as customer_address, u.phone as customer_phone, " +
                     "r.name as restaurant_name, r.address as restaurant_address, ag.name as agent_name " +
                     "FROM deliveries d JOIN orders o ON d.order_id=o.id " +
                     "JOIN users u ON o.user_id=u.id " +
                     "JOIN restaurants r ON o.restaurant_id=r.id " +
                     "LEFT JOIN users ag ON d.delivery_agent_id=ag.id " +
                     "WHERE d.order_id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapDelivery(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public int countByStatus(String status) {
        String sql = "SELECT COUNT(*) FROM deliveries WHERE status=?";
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

    private Delivery mapDelivery(ResultSet rs) throws SQLException {
        Delivery d = new Delivery();
        d.setId(rs.getInt("id"));
        d.setOrderId(rs.getInt("order_id"));
        d.setDeliveryAgentId((Integer) rs.getObject("delivery_agent_id"));
        d.setPickupTime(rs.getTimestamp("pickup_time"));
        d.setDeliveredTime(rs.getTimestamp("delivered_time"));
        d.setStatus(rs.getString("status"));
        d.setDeliveryNotes(rs.getString("delivery_notes"));
        d.setCreatedAt(rs.getTimestamp("created_at"));
        d.setOrderNumber(rs.getString("order_number"));
        d.setCustomerName(rs.getString("customer_name"));
        d.setCustomerAddress(rs.getString("customer_address"));
        d.setCustomerPhone(rs.getString("customer_phone"));
        d.setRestaurantName(rs.getString("restaurant_name"));
        d.setRestaurantAddress(rs.getString("restaurant_address"));
        try { d.setAgentName(rs.getString("agent_name")); } catch (Exception ignored) {}
        try { d.setAgentPhone(rs.getString("agent_phone")); } catch (Exception ignored) {}
        return d;
    }
}
