package com.dto;

public record CartItemDto(
        int stockBatchId,
        String name,
        double unitPrice,
        int quantity
) {}