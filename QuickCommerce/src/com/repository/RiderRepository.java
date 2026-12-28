package com.repository;

import com.dto.RiderOrderDto;
import com.utility.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class RiderRepository {

    // 1.Fetch rider.id using logged-in username
    public int getRiderIdByUsername(String username) throws SQLException {
        String sql = """
                SELECT r.id
                FROM rider r
                JOIN user u ON r.user_id = u.id
                WHERE u.username = ?
                """;
        try (Connection con = DBConnection.dbConnect();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, username);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getInt("id");
            }
            throw new SQLException("Rider not found for username: " + username);
        }
    }

    // 2.Check current availability(true:Available,false:Busy)
    public boolean isRiderAvailable(int riderId) throws SQLException {
        String sql = "SELECT is_available FROM rider WHERE id = ?";
        try (Connection con = DBConnection.dbConnect();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, riderId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getBoolean("is_available");
            }
            throw new SQLException("Rider not found with ID: " + riderId);
        }
    }

    // Option 1: View placed & unassigned or already assigned to this rider
    public List<RiderOrderDto> getAvailableAndAssignedOrders(int riderId) throws SQLException {
        List<RiderOrderDto> list = new ArrayList<>();
        String sql = """
                SELECT o.id AS order_id,
                       c.name AS customer_name,
                       ct.primary_contact AS phone,
                       CONCAT(a.street, ', ', a.city, ', ', a.state, ' - ', a.pincode) AS delivery_address,
                       o.final_amount,
                       o.order_status,
                       o.rider_id
                FROM orders o
                JOIN customer c ON o.customer_id = c.id
                JOIN contact ct ON c.contact_id = ct.id
                JOIN address a ON c.address_id = a.id
                WHERE (o.order_status = 'PLACED' AND o.rider_id IS NULL)
                   OR o.rider_id = ?
                ORDER BY o.placed_at ASC
                """;
        try (Connection con = DBConnection.dbConnect();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, riderId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                int rId = rs.getInt("rider_id");
                Integer assignedRiderId = (rId==0) ? null : rId;
                list.add(new RiderOrderDto(
                        rs.getInt("order_id"),
                        rs.getString("customer_name"),
                        rs.getString("phone"),
                        rs.getString("delivery_address"),
                        rs.getDouble("final_amount"),
                        rs.getString("order_status"),
                        assignedRiderId
                ));
            }
        }
        return list;
    }

    // Option 2: Self-accept an open order
    public int acceptOrder(int orderId, int riderId) throws SQLException {
        String sql = """
                UPDATE orders
                SET rider_id = ?, order_status = 'OUT_FOR_DELIVERY'
                WHERE id = ? AND order_status = 'PLACED' AND rider_id IS NULL
                """;
        try (Connection con = DBConnection.dbConnect();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, riderId);
            ps.setInt(2, orderId);
            return ps.executeUpdate();
        }
    }

    // Option 3: Mark an assigned order as delivered
    public int markOrderDelivered(int orderId, int riderId) throws SQLException {
        String sql = """
                UPDATE orders
                SET order_status = 'DELIVERED', delivered_at = NOW()
                WHERE id = ? AND rider_id = ? AND order_status = 'OUT_FOR_DELIVERY'
                """;
        try (Connection con = DBConnection.dbConnect();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            ps.setInt(2, riderId);
            return ps.executeUpdate();
        }
    }

    // Option 4: Toggle rider availability
    public boolean toggleAvailability(int riderId) throws SQLException {
        String sql = "UPDATE rider SET is_available = NOT is_available WHERE id = ?";
        try (Connection con = DBConnection.dbConnect();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, riderId);
            ps.executeUpdate();
        }
        return isRiderAvailable(riderId);
    }
}