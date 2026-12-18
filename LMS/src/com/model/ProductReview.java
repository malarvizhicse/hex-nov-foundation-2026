package com.model;

public class ProductReview {
    private int id;
    private int rating;
    private String review_text;
    private Product product;

    public ProductReview() {
    }

    public ProductReview(int id, int rating, String review_text, Product product) {
        this.id = id;
        this.rating = rating;
        this.review_text = review_text;
        this.product = product;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getRating() {
        return rating;
    }

    public void setRating(int rating) {
        this.rating = rating;
    }

    public String getReview_text() {
        return review_text;
    }

    public void setReview_text(String review_text) {
        this.review_text = review_text;
    }

    public Product getProduct() {
        return product;
    }

    public void setProduct(Product product) {
        this.product = product;
    }

    @Override
    public String toString() {
        return "ProductReview{id=" + id + ", rating=" + rating +
                ", reviewText='" + review_text + "', product=" + product + '}';
    }
}