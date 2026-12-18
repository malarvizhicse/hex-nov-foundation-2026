package com.dao.impl;

import com.dao.ProductReviewDao;
import com.dto.ProductReviewDto;
import com.repository.ProductReviewRepository;
import java.util.List;

public class ProductReviewDaoImpl implements ProductReviewDao {
    ProductReviewRepository repo = new ProductReviewRepository();

    @Override
    public List<ProductReviewDto> getReviewsByProductId(int productId) {
        return repo.getReviewsByProductId(productId);
    }
}