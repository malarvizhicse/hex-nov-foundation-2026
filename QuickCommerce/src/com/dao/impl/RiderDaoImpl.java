package com.dao.impl;

import com.dao.RiderDao;
import com.dto.RiderOrderDto;
import com.repository.RiderRepository;

import java.sql.SQLException;
import java.util.Collections;
import java.util.List;

public class RiderDaoImpl implements RiderDao {

    private final RiderRepository riderRepository = new RiderRepository();

    @Override
    public int getRiderIdByUsername(String username) {
        try {
            return riderRepository.getRiderIdByUsername(username);
        } catch (SQLException e) {
            IO.println("Error fetching rider profile: " + e.getMessage());
            return -1;
        }
    }

    @Override
    public boolean isRiderAvailable(int riderId) {
        try {
            return riderRepository.isRiderAvailable(riderId);
        } catch (SQLException e) {
            IO.println("Error checking availability: " + e.getMessage());
            return false;
        }
    }

    @Override
    public List<RiderOrderDto> getAvailableAndAssignedOrders(int riderId) {
        try {
            return riderRepository.getAvailableAndAssignedOrders(riderId);
        } catch (SQLException e) {
            IO.println("Error fetching orders: " + e.getMessage());
            return Collections.emptyList();
        }
    }

    @Override
    public void acceptOrder(int orderId, int riderId) {
        try {
            int rows = riderRepository.acceptOrder(orderId, riderId);
            if (rows > 0) {
                IO.println("Order #" + orderId + " accepted! Status updated to OUT_FOR_DELIVERY.");
            } else {
                IO.println("Could not accept Order #" + orderId + ". It may already be assigned or invalid.");
            }
        } catch (SQLException e) {
            IO.println("Error accepting order: " + e.getMessage());
        }
    }

    @Override
    public void markOrderDelivered(int orderId, int riderId) {
        try {
            int rows = riderRepository.markOrderDelivered(orderId, riderId);
            if (rows > 0) {
                IO.println("Order #" + orderId + " marked as DELIVERED!");
            } else {
                IO.println("Could not mark Order #" + orderId + " as delivered. Check if it is assigned to you and OUT_FOR_DELIVERY.");
            }
        } catch (SQLException e) {
            IO.println("Error updating order status: " + e.getMessage());
        }
    }

    @Override
    public void toggleAvailability(int riderId) {
        try {
            boolean newStatus = riderRepository.toggleAvailability(riderId);
            IO.println("Availability updated! You are now: " + (newStatus ? "AVAILABLE" : "BUSY / OFFLINE"));
        } catch (SQLException e) {
            IO.println("Error toggling availability: " + e.getMessage());
        }
    }
}