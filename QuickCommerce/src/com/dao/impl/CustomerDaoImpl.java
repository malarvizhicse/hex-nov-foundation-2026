package com.dao.impl;

import com.dao.CustomerDao;
import com.dto.CustomerOrderDto;
import com.dto.CustomerProductDto;
import com.repository.CustomerRepository;

import java.sql.SQLException;
import java.util.Collections;
import java.util.List;

public class CustomerDaoImpl implements CustomerDao {

    private final CustomerRepository customerRepository = new CustomerRepository();

    @Override
    public int getCustomerIdByUsername(String username) {
        try {
            return customerRepository.getCustomerIdByUsername(username);
        } catch (SQLException e) {
            IO.println("Error fetching customer profile: " + e.getMessage());
            return -1;
        }
    }

    @Override
    public List<CustomerProductDto> getAvailableProducts() {
        try {
            return customerRepository.getAvailableProducts();
        } catch (SQLException e) {
            IO.println("Error fetching products: " + e.getMessage());
            return Collections.emptyList();
        }
    }

    @Override
    public List<CustomerProductDto> searchProducts(String keyword) {
        String search = keyword.toLowerCase();
        return getAvailableProducts().stream()
                .filter(p -> p.name().toLowerCase().contains(search)
                        || p.category().toLowerCase().contains(search))
                .toList();
    }

    @Override
    public int createOrder(int customerId) {
        try {
            return customerRepository.createOrder(customerId);
        } catch (SQLException e) {
            IO.println("Error creating order: " + e.getMessage());
            return -1;
        }
    }

    @Override
    public boolean addOrderItem(int orderId, int stockBatchId, int quantity, double unitPrice) {
        try {
            customerRepository.addOrderItemTxn(orderId, stockBatchId, quantity, unitPrice);
            return true;
        } catch (SQLException e) {
            IO.println("Item could not be added: " + e.getMessage());
            return false;
        }
    }

    @Override
    public void finalizeOrder(int orderId, double subtotal, String couponCode, double discount, double finalAmount) {
        try {
            customerRepository.finalizeOrder(orderId, subtotal, couponCode, discount, finalAmount);
            IO.println("Order #" + orderId + " placed successfully! Final Amount: Rs." + finalAmount);
        } catch (SQLException e) {
            IO.println("Error finalizing order: " + e.getMessage());
        }
    }

    @Override
    public List<CustomerOrderDto> getCustomerOrders(int customerId) {
        try {
            return customerRepository.getCustomerOrders(customerId);
        } catch (SQLException e) {
            IO.println("Error fetching orders: " + e.getMessage());
            return Collections.emptyList();
        }
    }

    @Override
    public void writeOrderReview(int customerId, int orderId, double rating, String reviewText) {
        try {
            customerRepository.addOrderReview(customerId, orderId, rating, reviewText);
            IO.println("Thank you! Your review has been submitted.");
        } catch (SQLException e) {
            // Will also display trg_order_review_check SIGNAL message
            IO.println("Review rejected: " + e.getMessage());
        }
    }
    @Override
    public void cancelOrder(int orderId, int customerId) {
        try {
            boolean cancelled = customerRepository.cancelOrder(orderId, customerId);
            if (cancelled) {
                IO.println("Order #" + orderId + " has been CANCELLED and stock has been restored.");
            } else {
                IO.println("Could not cancel Order #" + orderId + ". Only unassigned 'PLACED' orders can be cancelled.");
            }
        } catch (SQLException e) {
            IO.println("Error cancelling order: " + e.getMessage());
        }
    }
}
