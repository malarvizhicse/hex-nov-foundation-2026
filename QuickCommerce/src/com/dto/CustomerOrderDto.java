package com.dto;
public record CustomerOrderDto(
        int orderId,
        int customerId,
        String customerName,
        double finalAmount,
        String orderStatus
) {}