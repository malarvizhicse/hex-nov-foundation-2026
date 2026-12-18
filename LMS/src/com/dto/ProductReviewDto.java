package com.dto;

public record ProductReviewDto(
        int reviewId,
        int rating,
        String reviewText,
        int productId,
        String productName
) {
}