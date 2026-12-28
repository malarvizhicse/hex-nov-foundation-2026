package com.controller;

import com.dao.ManagerDao;
import com.dao.impl.ManagerDaoImpl;
import com.dto.ProductDto;
import com.dto.StockDto;
import com.model.Product;

import java.util.List;
import java.util.Scanner;

public class ManagerController {
    Scanner sc = new Scanner(System.in);
    ManagerDao managerDao = new ManagerDaoImpl();

    public void displayMenu() {
        IO.println("----------STORE MANAGER------------");
        IO.println("1 to Add Product (Stored Procedure)");
        IO.println("2 to View All Products");
        IO.println("3 to Search Product by ID");
        IO.println("4 to Update Product");
        IO.println("5 to Delete Product");
        IO.println("6 to View Products by Category");
        IO.println("7 to View Remaining Stock");
        IO.println("0 to Exit");
        IO.println("-----------------------------------");
    }

    public void showManagerMenu() {
        while (true) {
            displayMenu();
            int input = sc.nextInt();
            sc.nextLine(); // consume newline
            if (input == 0) {
                IO.println("Logging out from Manager menu...");
                break;
            }
            switch (input) {
                case 1 -> addProduct();
                case 2 -> {
                    List<ProductDto> list = getAllProducts();
                    list.forEach(System.out::println);
                }
                case 3 -> searchProductById();
                case 4 -> updateProduct();
                case 5 -> deleteProduct();
                case 6 -> {
                    List<ProductDto> list = getProductsByCategory();
                    list.forEach(System.out::println);
                }
                case 7 -> {
                    List<StockDto> list = getRemainingStock();
                    list.forEach(System.out::println);
                }
                default -> IO.println("Invalid input, try again");
            }
        }
    }

    public void addProduct() {
        IO.println("Enter product name: ");
        String name = sc.nextLine();
        IO.println("Enter category: ");
        String category = sc.nextLine();
        IO.println("Enter unit price: ");
        double price = sc.nextDouble();
        IO.println("Enter reorder level: ");
        int reorderLevel = sc.nextInt();
        IO.println("Enter initial stock quantity: ");
        int initialStock = sc.nextInt();
        IO.println("Enter dark store ID (e.g., 1): ");
        int darkStoreId = sc.nextInt();
        sc.nextLine();

        Product product = new Product();
        product.setName(name);
        product.setCategory(category);
        product.setUnitPrice(price);
        product.setReorderLevel(reorderLevel);

        managerDao.addProduct(product, initialStock, darkStoreId);
    }

    public List<ProductDto> getAllProducts() {
        return managerDao.getAllProducts();
    }

    public void searchProductById() {
        IO.println("Enter Product ID to search: ");
        int id = sc.nextInt();
        sc.nextLine();
        ProductDto dto = managerDao.getProductById(id);
        if (dto != null) {
            IO.println(dto);
        } else {
            IO.println("Product not found with ID: " + id);
        }
    }

    public void updateProduct() {
        IO.println("Enter Product ID to update: ");
        int id = sc.nextInt();
        sc.nextLine();

        ProductDto existing = managerDao.getProductById(id);
        if (existing == null) {
            IO.println("Product not found with ID: " + id);
            return;
        }

        IO.println("Current Product: " + existing);
        IO.println("What do you want to update?");
        IO.println("1. Update Name");
        IO.println("2. Update Category");
        IO.println("3. Update Unit Price");
        IO.println("4. Update Reorder Level");
        IO.println("5. Update All");
        int choice = sc.nextInt();
        sc.nextLine();

        String name = existing.name();
        String category = existing.category();
        double price = existing.unitPrice();
        int reorderLevel = existing.reorderLevel();

        switch (choice) {
            case 1 -> {
                IO.println("Enter new product name: ");
                name = sc.nextLine();
            }
            case 2 -> {
                IO.println("Enter new category: ");
                category = sc.nextLine();
            }
            case 3 -> {
                IO.println("Enter new unit price: ");
                price = sc.nextDouble();
                sc.nextLine();
            }
            case 4 -> {
                IO.println("Enter new reorder level: ");
                reorderLevel = sc.nextInt();
                sc.nextLine();
            }
            case 5 -> {
                IO.println("Enter new product name: ");
                name = sc.nextLine();
                IO.println("Enter new category: ");
                category = sc.nextLine();
                IO.println("Enter new unit price: ");
                price = sc.nextDouble();
                IO.println("Enter new reorder level: ");
                reorderLevel = sc.nextInt();
                sc.nextLine();
            }
            default -> {
                IO.println("Invalid choice.");
                return;
            }
        }

        Product product = new Product(id, name, category, price, reorderLevel);
        managerDao.updateProduct(product);
    }

    public void deleteProduct() {
        IO.println("Enter Product ID to delete: ");
        int id = sc.nextInt();
        sc.nextLine();
        managerDao.deleteProduct(id);
    }

    public List<ProductDto> getProductsByCategory() {
        return managerDao.getProductsByCategory();
    }

    public List<StockDto> getRemainingStock() {
        return managerDao.getRemainingStock();
    }
}