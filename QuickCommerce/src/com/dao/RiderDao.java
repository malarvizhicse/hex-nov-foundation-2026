package com.dao;

import com.dto.RiderOrderDto;
import java.util.List;

public interface RiderDao {
    int getRiderIdByUsername(String username);
    boolean isRiderAvailable(int riderId);
    List<RiderOrderDto> getAvailableAndAssignedOrders(int riderId);
    void acceptOrder(int orderId, int riderId);
    void markOrderDelivered(int orderId, int riderId);
    void toggleAvailability(int riderId);
}