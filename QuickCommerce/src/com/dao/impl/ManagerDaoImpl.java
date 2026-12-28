package com.dao.impl;

import com.dao.ManagerDao;
import com.dto.ProductDto;
import com.dto.StockDto;
import com.model.Product;
import com.repository.ManagerRepository;

import java.sql.SQLException;
import java.util.List;
import java.util.Scanner;

public class ManagerDaoImpl implements ManagerDao {
    ManagerRepository managerRepository = new ManagerRepository();
    Scanner sc = new Scanner(System.in);

    @Override
    public void addProduct(Product product, int initialStock, int darkStoreId) {
        try {
            managerRepository.addProduct(product, initialStock, darkStoreId);
            IO.println("Product and initial stock added successfully!");
        } catch (SQLException e) {
            IO.println("Error adding product: " + e.getMessage());
        }
    }

    @Override
    public List<ProductDto> getAllProducts() {
        return managerRepository.getAllProducts();
    }

    @Override
    public ProductDto getProductById(int id) {
        return managerRepository.getProductById(id);
    }

    @Override
    public void updateProduct(Product product) {
        try {
            int rows = managerRepository.updateProduct(product);
            if (rows > 0) {
                IO.println("Product updated successfully!");
            } else {
                IO.println("Product ID not found.");
            }
        } catch (SQLException e) {
            IO.println("Error updating product: " + e.getMessage());
        }
    }

    @Override
    public void deleteProduct(int id) {
        try {
            int rows = managerRepository.deleteProduct(id);
            if (rows > 0) {
                IO.println("Product deleted successfully!");
            } else {
                IO.println("Product ID not found.");
            }
        } catch (SQLException e) {
            IO.println("Error deleting product: " + e.getMessage());
        }
    }

    @Override
    public List<ProductDto> getProductsByCategory() {
        List<ProductDto> list = managerRepository.getAllProducts();

        List<String> listCategory = list.stream()
                .map(p -> p.category())
                .distinct()
                .toList();

        int count = 1;
        for (String cat : listCategory) {
            IO.println("Press " + count++ + " for " + cat);
        }
        int input = sc.nextInt();
        if (input < 1 || input > listCategory.size()) {
            IO.println("Invalid category..");
            return List.of();
        }

        return list.stream()
                .filter(dto -> dto.category().equalsIgnoreCase(listCategory.get(input - 1)))
                .toList();
    }

    @Override
    public List<StockDto> getRemainingStock() {
        return managerRepository.getRemainingStock();
    }
}