package com.dto;

public record ProductDto(
        int id,
        String name,
        String category,
        double unitPrice,
        int reorderLevel
) { }