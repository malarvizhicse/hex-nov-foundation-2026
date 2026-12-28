package com.dto;

public record RiderOrderDto(
        int orderId,
        String customerName,
        String phone,
        String deliveryAddress,
        double finalAmount,
        String orderStatus,
        Integer riderId
) {}
