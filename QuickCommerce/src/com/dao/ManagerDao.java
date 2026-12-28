package com.dao;

import com.dto.ProductDto;
import com.dto.StockDto;
import com.model.Product;
import java.util.List;

public interface ManagerDao {
    void addProduct(Product product, int initialStock, int darkStoreId);
    List<ProductDto> getAllProducts();
    ProductDto getProductById(int id);
    void updateProduct(Product product);
    void deleteProduct(int id);
    List<ProductDto> getProductsByCategory();
    List<StockDto> getRemainingStock();
}