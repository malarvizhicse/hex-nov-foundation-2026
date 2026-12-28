package com.dao;

import com.dto.CustomerOrderDto;
import com.dto.CustomerProductDto;
import java.util.List;

public interface CustomerDao {
    int getCustomerIdByUsername(String username);
    List<CustomerProductDto> getAvailableProducts();
    List<CustomerProductDto> searchProducts(String keyword);
    int createOrder(int customerId);
    boolean addOrderItem(int orderId, int stockBatchId, int quantity, double unitPrice);
    void finalizeOrder(int orderId, double subtotal, String couponCode, double discount, double finalAmount);
    List<CustomerOrderDto> getCustomerOrders(int customerId);
    void writeOrderReview(int customerId, int orderId, double rating, String reviewText);
    void cancelOrder(int orderId, int customerId);
}