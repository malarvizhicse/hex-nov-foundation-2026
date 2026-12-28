package com.dto;
public record CustomerProductDto(
        int productId,
        String name,
        String category,
        double unitPrice,
        int stockBatchId,
        int quantityAvailable
) {}