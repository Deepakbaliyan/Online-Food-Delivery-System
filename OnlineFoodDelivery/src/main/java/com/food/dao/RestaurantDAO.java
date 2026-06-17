package com.food.dao;

import com.food.model.Restaurant;
import com.food.util.DBConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class RestaurantDAO {

    public List<Restaurant> getAll() {
        List<Restaurant> list = new ArrayList<>();
        String sql = "SELECT r.*, (SELECT COUNT(*) FROM menu_items WHERE restaurant_id=r.id) as menu_count FROM restaurants r ORDER BY r.rating DESC";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) list.add(mapRestaurant(rs));
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Restaurant> getApproved() {
        List<Restaurant> list = new ArrayList<>();
        String sql = "SELECT r.*, (SELECT COUNT(*) FROM menu_items WHERE restaurant_id=r.id) as menu_count FROM restaurants r WHERE r.status='approved' AND r.is_available=TRUE ORDER BY r.rating DESC";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) list.add(mapRestaurant(rs));
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public Restaurant getById(int id) {
        String sql = "SELECT r.*, (SELECT COUNT(*) FROM menu_items WHERE restaurant_id=r.id) as menu_count FROM restaurants r WHERE r.id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRestaurant(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public Restaurant getByUserId(int userId) {
        String sql = "SELECT r.*, (SELECT COUNT(*) FROM menu_items WHERE restaurant_id=r.id) as menu_count FROM restaurants r WHERE r.user_id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRestaurant(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<Restaurant> search(String keyword, String cuisine) {
        List<Restaurant> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder("SELECT r.*, (SELECT COUNT(*) FROM menu_items WHERE restaurant_id=r.id) as menu_count FROM restaurants r WHERE r.status='approved' AND r.is_available=TRUE");
        List<String> params = new ArrayList<>();

        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append(" AND (r.name LIKE ? OR r.description LIKE ?)");
        }
        if (cuisine != null && !cuisine.trim().isEmpty()) {
            sql.append(" AND r.cuisine=?");
        }
        sql.append(" ORDER BY r.rating DESC");

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            int idx = 1;
            if (keyword != null && !keyword.trim().isEmpty()) {
                String kw = "%" + keyword + "%";
                ps.setString(idx++, kw);
                ps.setString(idx++, kw);
            }
            if (cuisine != null && !cuisine.trim().isEmpty()) {
                ps.setString(idx++, cuisine);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRestaurant(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<String> getCuisines() {
        List<String> list = new ArrayList<>();
        String sql = "SELECT DISTINCT cuisine FROM restaurants WHERE status='approved' ORDER BY cuisine";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) list.add(rs.getString("cuisine"));
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean save(Restaurant r) {
        String sql = "INSERT INTO restaurants (user_id, name, description, cuisine, phone, address, city, state, pincode, image, delivery_fee, min_order, delivery_time, status) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, r.getUserId());
            ps.setString(2, r.getName());
            ps.setString(3, r.getDescription());
            ps.setString(4, r.getCuisine());
            ps.setString(5, r.getPhone());
            ps.setString(6, r.getAddress());
            ps.setString(7, r.getCity());
            ps.setString(8, r.getState());
            ps.setString(9, r.getPincode());
            ps.setString(10, r.getImage());
            ps.setBigDecimal(11, r.getDeliveryFee());
            ps.setBigDecimal(12, r.getMinOrder());
            ps.setString(13, r.getDeliveryTime());
            ps.setString(14, r.getStatus());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean update(Restaurant r) {
        String sql = "UPDATE restaurants SET name=?, description=?, cuisine=?, phone=?, address=?, city=?, state=?, pincode=?, image=?, delivery_fee=?, min_order=?, delivery_time=?, is_available=?, opening_time=?, closing_time=? WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, r.getName());
            ps.setString(2, r.getDescription());
            ps.setString(3, r.getCuisine());
            ps.setString(4, r.getPhone());
            ps.setString(5, r.getAddress());
            ps.setString(6, r.getCity());
            ps.setString(7, r.getState());
            ps.setString(8, r.getPincode());
            ps.setString(9, r.getImage());
            ps.setBigDecimal(10, r.getDeliveryFee());
            ps.setBigDecimal(11, r.getMinOrder());
            ps.setString(12, r.getDeliveryTime());
            ps.setBoolean(13, r.isAvailable());
            ps.setTime(14, r.getOpeningTime());
            ps.setTime(15, r.getClosingTime());
            ps.setInt(16, r.getId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean updateStatus(int id, String status) {
        String sql = "UPDATE restaurants SET status=? WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean delete(int id) {
        String sql = "DELETE FROM restaurants WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public int count() {
        String sql = "SELECT COUNT(*) FROM restaurants";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    private Restaurant mapRestaurant(ResultSet rs) throws SQLException {
        Restaurant r = new Restaurant();
        r.setId(rs.getInt("id"));
        r.setUserId(rs.getInt("user_id"));
        r.setName(rs.getString("name"));
        r.setDescription(rs.getString("description"));
        r.setCuisine(rs.getString("cuisine"));
        r.setPhone(rs.getString("phone"));
        r.setAddress(rs.getString("address"));
        r.setCity(rs.getString("city"));
        r.setState(rs.getString("state"));
        r.setPincode(rs.getString("pincode"));
        r.setImage(rs.getString("image"));
        r.setRating(rs.getDouble("rating"));
        r.setDeliveryFee(rs.getBigDecimal("delivery_fee"));
        r.setMinOrder(rs.getBigDecimal("min_order"));
        r.setDeliveryTime(rs.getString("delivery_time"));
        r.setAvailable(rs.getBoolean("is_available"));
        r.setStatus(rs.getString("status"));
        r.setOpeningTime(rs.getTime("opening_time"));
        r.setClosingTime(rs.getTime("closing_time"));
        r.setCreatedAt(rs.getTimestamp("created_at"));
        try { r.setMenuItemCount(rs.getInt("menu_count")); } catch (Exception ignored) {}
        return r;
    }
}
