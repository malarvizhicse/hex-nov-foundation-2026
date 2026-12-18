package com.repository;

import com.dto.ProductReviewDto;
import com.utility.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class ProductReviewRepository {
    public List<ProductReviewDto> getReviewsByProductId(int productId) {
        List<ProductReviewDto> list = new ArrayList<>();
        String sql = """
                select r.id as review_id,
                r.rating,
                r.review_text,
                p.id as product_id,
                p.name as product_name
                from product_review r
                join product p on r.product_id = p.id
                where r.product_id = ?
                """;

        try (Connection con = DBConnection.dbConnect();
             PreparedStatement stmt = con.prepareStatement(sql)) {
            stmt.setInt(1, productId);
            try (ResultSet rst = stmt.executeQuery()) {
                while (rst.next()) {
                    ProductReviewDto dto = new ProductReviewDto(
                            rst.getInt("review_id"),
                            rst.getInt("rating"),
                            rst.getString("review_text"),
                            rst.getInt("product_id"),
                            rst.getString("product_name")
                    );
                    list.add(dto);
                }
            }
        } catch (SQLException e) {
            System.out.println("Operation denied: " + e.getMessage());
        }
        return list;
    }
}