package com.food.dao;

import com.food.model.MenuItem;
import com.food.util.DBConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class MenuDAO {

    public List<MenuItem> getByRestaurant(int restaurantId) {
        List<MenuItem> list = new ArrayList<>();
        String sql = "SELECT m.*, c.name as category_name FROM menu_items m LEFT JOIN categories c ON m.category_id=c.id WHERE m.restaurant_id=? AND m.is_available=TRUE ORDER BY m.category_id, m.name";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, restaurantId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapMenuItem(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public MenuItem getById(int id) {
        String sql = "SELECT m.*, r.name as restaurant_name FROM menu_items m JOIN restaurants r ON m.restaurant_id=r.id WHERE m.id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapMenuItem(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean save(MenuItem item) {
        String sql = "INSERT INTO menu_items (restaurant_id, category_id, name, description, price, discount_price, image, is_vegetarian, preparation_time) VALUES (?,?,?,?,?,?,?,?,?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, item.getRestaurantId());
            if (item.getCategoryId() != null) ps.setInt(2, item.getCategoryId());
            else ps.setNull(2, Types.INTEGER);
            ps.setString(3, item.getName());
            ps.setString(4, item.getDescription());
            ps.setBigDecimal(5, item.getPrice());
            ps.setBigDecimal(6, item.getDiscountPrice());
            ps.setString(7, item.getImage());
            ps.setBoolean(8, item.isVegetarian());
            ps.setInt(9, item.getPreparationTime());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean update(MenuItem item) {
        String sql = "UPDATE menu_items SET name=?, description=?, price=?, discount_price=?, image=?, is_available=?, is_vegetarian=?, preparation_time=? WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, item.getName());
            ps.setString(2, item.getDescription());
            ps.setBigDecimal(3, item.getPrice());
            ps.setBigDecimal(4, item.getDiscountPrice());
            ps.setString(5, item.getImage());
            ps.setBoolean(6, item.isAvailable());
            ps.setBoolean(7, item.isVegetarian());
            ps.setInt(8, item.getPreparationTime());
            ps.setInt(9, item.getId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean delete(int id) {
        String sql = "DELETE FROM menu_items WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public int countByRestaurant(int restaurantId) {
        String sql = "SELECT COUNT(*) FROM menu_items WHERE restaurant_id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, restaurantId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    private MenuItem mapMenuItem(ResultSet rs) throws SQLException {
        MenuItem m = new MenuItem();
        m.setId(rs.getInt("id"));
        m.setRestaurantId(rs.getInt("restaurant_id"));
        m.setCategoryId((Integer) rs.getObject("category_id"));
        m.setName(rs.getString("name"));
        m.setDescription(rs.getString("description"));
        m.setPrice(rs.getBigDecimal("price"));
        m.setDiscountPrice(rs.getBigDecimal("discount_price"));
        m.setImage(rs.getString("image"));
        m.setVegetarian(rs.getBoolean("is_vegetarian"));
        m.setAvailable(rs.getBoolean("is_available"));
        m.setPreparationTime(rs.getInt("preparation_time"));
        m.setRating(rs.getDouble("rating"));
        m.setCreatedAt(rs.getTimestamp("created_at"));
        try { m.setCategoryName(rs.getString("category_name")); } catch (Exception ignored) {}
        try { m.setRestaurantName(rs.getString("restaurant_name")); } catch (Exception ignored) {}
        return m;
    }
}
