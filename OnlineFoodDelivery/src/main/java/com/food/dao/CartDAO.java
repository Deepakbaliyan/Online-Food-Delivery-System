package com.food.dao;

import com.food.model.CartItem;
import com.food.util.DBConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CartDAO {

    public List<CartItem> getByUser(int userId) {
        List<CartItem> list = new ArrayList<>();
        String sql = "SELECT c.*, m.name as item_name, m.image as item_image, r.name as rest_name, m.is_vegetarian " +
                     "FROM cart c JOIN menu_items m ON c.menu_item_id=m.id " +
                     "JOIN restaurants r ON c.restaurant_id=r.id WHERE c.user_id=? ORDER BY c.added_at";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapCartItem(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean add(CartItem item) {
        CartItem existing = findByUserAndItem(item.getUserId(), item.getMenuItemId());
        if (existing != null) {
            return updateQuantity(existing.getId(), existing.getQuantity() + item.getQuantity());
        }
        String sql = "INSERT INTO cart (user_id, menu_item_id, restaurant_id, quantity, price) VALUES (?,?,?,?,?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, item.getUserId());
            ps.setInt(2, item.getMenuItemId());
            ps.setInt(3, item.getRestaurantId());
            ps.setInt(4, item.getQuantity());
            ps.setBigDecimal(5, item.getPrice());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public CartItem findByUserAndItem(int userId, int menuItemId) {
        String sql = "SELECT * FROM cart WHERE user_id=? AND menu_item_id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, menuItemId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    CartItem ci = new CartItem();
                    ci.setId(rs.getInt("id"));
                    ci.setUserId(rs.getInt("user_id"));
                    ci.setMenuItemId(rs.getInt("menu_item_id"));
                    ci.setRestaurantId(rs.getInt("restaurant_id"));
                    ci.setQuantity(rs.getInt("quantity"));
                    ci.setPrice(rs.getBigDecimal("price"));
                    return ci;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean updateQuantity(int cartId, int quantity) {
        String sql = "UPDATE cart SET quantity=? WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, quantity);
            ps.setInt(2, cartId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean delete(int id) {
        String sql = "DELETE FROM cart WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean clearByUser(int userId) {
        String sql = "DELETE FROM cart WHERE user_id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.executeUpdate();
            return true;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public int countByUser(int userId) {
        String sql = "SELECT COUNT(*) FROM cart WHERE user_id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    private CartItem mapCartItem(ResultSet rs) throws SQLException {
        CartItem ci = new CartItem();
        ci.setId(rs.getInt("id"));
        ci.setUserId(rs.getInt("user_id"));
        ci.setMenuItemId(rs.getInt("menu_item_id"));
        ci.setRestaurantId(rs.getInt("restaurant_id"));
        ci.setQuantity(rs.getInt("quantity"));
        ci.setPrice(rs.getBigDecimal("price"));
        ci.setAddedAt(rs.getTimestamp("added_at"));
        ci.setMenuItemName(rs.getString("item_name"));
        ci.setMenuItemImage(rs.getString("item_image"));
        ci.setRestaurantName(rs.getString("rest_name"));
        ci.setVegetarian(rs.getBoolean("is_vegetarian"));
        return ci;
    }
}
