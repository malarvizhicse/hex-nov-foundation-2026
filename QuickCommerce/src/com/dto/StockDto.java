package com.dto;

public record StockDto(
        int productId,
        String productName,
        String category,
        int reorderLevel,
        int totalStockRemaining
) { }