package com.controller;

import com.dao.CustomerDao;
import com.dao.impl.CustomerDaoImpl;
import com.dto.CartItemDto;
import com.dto.CustomerOrderDto;
import com.dto.CustomerProductDto;

import java.util.ArrayList;
import java.util.List;
import java.util.Scanner;

public class CustomerController {

    private final CustomerDao customerDao = new CustomerDaoImpl();
    private final Scanner sc = new Scanner(System.in);

    public void showCustomerMenu(String username) {
        int customerId = customerDao.getCustomerIdByUsername(username);
        if (customerId == -1) {
            IO.println("Could not load customer account. Returning to main menu.");
            return;
        }

        List<CartItemDto> cart = new ArrayList<>();
        int choice;
        do {
            IO.println("\n===== CUSTOMER MENU (" + username + " | Cart: " + cart.size() + " items) =====");
            IO.println("1. View Available Products");
            IO.println("2. Search Product (Name / Category)");
            IO.println("3. Add Item to Cart");
            IO.println("4. View Cart / Remove Item");
            IO.println("5. Checkout (Place Order from Cart)");
            IO.println("6. View My Orders");
            IO.println("7. Cancel Order (Only if PLACED)");
            IO.println("8. Write Order Review");
            IO.println("0. Logout");
            IO.println("Enter choice: ");
            choice = sc.nextInt();
            sc.nextLine();

            switch (choice) {
                case 1 -> viewAvailableProducts();
                case 2 -> searchProduct();
                case 3 -> addToCart(cart);
                case 4 -> viewOrRemoveCart(cart);
                case 5 -> checkout(customerId, cart);
                case 6 -> viewMyOrders(customerId);
                case 7 -> cancelOrder(customerId);
                case 8 -> writeOrderReview(customerId);
                case 0 -> IO.println("Logging out from Customer menu...");
                default -> IO.println("Invalid choice. Try again.");
            }
        } while (choice != 0);
    }

    private void viewAvailableProducts() {
        List<CustomerProductDto> products = customerDao.getAvailableProducts();
        if (products.isEmpty()) {
            IO.println("No products currently in stock.");
            return;
        }
        IO.println("\n--- Available Products ---");
        products.forEach(p -> IO.println(
                "Batch ID: " + p.stockBatchId()
                        + " | Product: " + p.name()
                        + " | Category: " + p.category()
                        + " | Price: Rs." + p.unitPrice()
                        + " | Available Qty: " + p.quantityAvailable()
        ));
    }

    private void searchProduct() {
        IO.println("Enter product name or category to search: ");
        String keyword = sc.nextLine();
        List<CustomerProductDto> results = customerDao.searchProducts(keyword);
        if (results.isEmpty()) {
            IO.println("No matching products found for '" + keyword + "'.");
            return;
        }
        IO.println("\n--- Search Results ---");
        results.forEach(p -> IO.println(
                "Batch ID: " + p.stockBatchId()
                        + " | Product: " + p.name()
                        + " | Category: " + p.category()
                        + " | Price: Rs." + p.unitPrice()
                        + " | Available Qty: " + p.quantityAvailable()
        ));
    }

    private void addToCart(List<CartItemDto> cart) {
        List<CustomerProductDto> products = customerDao.getAvailableProducts();
        if (products.isEmpty()) {
            IO.println("No products available right now.");
            return;
        }

        viewAvailableProducts();
        IO.println("Enter Batch ID to add to cart: ");
        int batchId = sc.nextInt();
        IO.println("Enter quantity: ");
        int qty = sc.nextInt();
        sc.nextLine();

        if (qty <= 0) {
            IO.println("Quantity must be greater than 0.");
            return;
        }

        CustomerProductDto selected = products.stream()
                .filter(p -> p.stockBatchId() == batchId)
                .findFirst()
                .orElse(null);

        if (selected == null) {
            IO.println("Invalid Batch ID.");
            return;
        }

        if (qty > selected.quantityAvailable()) {
            IO.println("Only " + selected.quantityAvailable() + " available in stock.");
            return;
        }

        // If already in cart, update quantity
        for (int i = 0; i < cart.size(); i++) {
            CartItemDto existing = cart.get(i);
            if (existing.stockBatchId() == batchId) {
                int newQty = existing.quantity() + qty;
                if (newQty > selected.quantityAvailable()) {
                    IO.println("Cannot add more. Total in cart would exceed available stock (" + selected.quantityAvailable() + ").");
                    return;
                }
                cart.set(i, new CartItemDto(batchId, selected.name(), selected.unitPrice(), newQty));
                IO.println("Updated " + selected.name() + " quantity in cart to " + newQty + ".");
                return;
            }
        }

        cart.add(new CartItemDto(batchId, selected.name(), selected.unitPrice(), qty));
        IO.println("Added " + qty + " x " + selected.name() + " to cart.");
    }

    private void viewOrRemoveCart(List<CartItemDto> cart) {
        if (cart.isEmpty()) {
            IO.println("Your cart is empty.");
            return;
        }

        double total = 0.0;
        IO.println("\n--- Your Cart ---");
        for (CartItemDto item : cart) {
            double lineTotal = item.unitPrice() * item.quantity();
            total += lineTotal;
            IO.println("Batch ID: " + item.stockBatchId()
                    + " | Product: " + item.name()
                    + " | Price: Rs." + item.unitPrice()
                    + " | Qty: " + item.quantity()
                    + " | Subtotal: Rs." + lineTotal);
        }
        IO.println("Cart Total: Rs." + total);

        IO.println("Enter Batch ID to remove from cart (or 0 to go back): ");
        int removeId = sc.nextInt();
        sc.nextLine();
        if (removeId == 0) return;

        boolean removed = cart.removeIf(item -> item.stockBatchId() == removeId);
        if (removed) {
            IO.println("Item removed from cart.");
        } else {
            IO.println("Batch ID " + removeId + " not found in cart.");
        }
    }

    private void checkout(int customerId, List<CartItemDto> cart) {
        if (cart.isEmpty()) {
            IO.println("Your cart is empty. Add items (Option 3) before checking out.");
            return;
        }

        double cartTotal = cart.stream().mapToDouble(i -> i.unitPrice() * i.quantity()).sum();
        IO.println("\n--- Checkout Summary ---");
        cart.forEach(i -> IO.println(i.quantity() + " x " + i.name() + " = Rs." + (i.unitPrice() * i.quantity())));
        IO.println("Subtotal: Rs." + cartTotal);

        IO.println("Enter coupon code (or press Enter to skip, e.g., FIRST10): ");
        String coupon = sc.nextLine().trim();

        double discount = 0.0;
        if (coupon.equalsIgnoreCase("FIRST10") && cartTotal >= 50) {
            discount = 10.0;
            IO.println("Coupon FIRST10 applied! Discount: Rs.10.0");
        } else if (!coupon.isBlank()) {
            IO.println("Coupon not applicable; proceeding without discount.");
            coupon = null;
        }

        int orderId = customerDao.createOrder(customerId);
        if (orderId == -1) return;

        double actualSubtotal = 0.0;
        int itemsAdded = 0;
        for (CartItemDto item : cart) {
            boolean success = customerDao.addOrderItem(orderId, item.stockBatchId(), item.quantity(), item.unitPrice());
            if (success) {
                actualSubtotal += item.unitPrice() * item.quantity();
                itemsAdded++;
            }
        }
        if (itemsAdded == 0) {
            IO.println("Checkout failed. No items could be added to Order #" + orderId + ".");
            return;
        }

        double finalAmount = actualSubtotal - discount;
        customerDao.finalizeOrder(orderId, actualSubtotal, coupon, discount, finalAmount);
        cart.clear();
        IO.println("Order #" + orderId + " placed successfully! Cart cleared.");
    }

    private void viewMyOrders(int customerId) {
        List<CustomerOrderDto> orders = customerDao.getCustomerOrders(customerId);
        if (orders.isEmpty()) {
            IO.println("You have not placed any orders yet.");
            return;
        }
        IO.println("\n--- My Orders ---");
        orders.forEach(o -> IO.println(
                "Order ID: " + o.orderId()
                        + " | Total: Rs." + o.finalAmount()
                        + " | Status: " + o.orderStatus()
        ));
    }

    private void cancelOrder(int customerId) {
        viewMyOrders(customerId);
        IO.println("Enter Order ID to cancel (only unassigned PLACED orders): ");
        int orderId = sc.nextInt();
        sc.nextLine();
        customerDao.cancelOrder(orderId, customerId);
    }

    private void writeOrderReview(int customerId) {
        List<CustomerOrderDto> orders = customerDao.getCustomerOrders(customerId);
        List<CustomerOrderDto> deliveredOrders = orders.stream()
                .filter(o -> o.orderStatus().equalsIgnoreCase("DELIVERED"))
                .toList();
        if (deliveredOrders.isEmpty()) {
            IO.println("You have no DELIVERED orders available to review.");
            return;
        }

        IO.println("\n--- Delivered Orders (Eligible for Review) ---");
        deliveredOrders.forEach(o -> IO.println(
                "Order ID: " + o.orderId()
                        + " | Total: Rs." + o.finalAmount()
                        + " | Status: " + o.orderStatus()
        ));

        IO.println("Enter Order ID to review: ");
        int orderId = sc.nextInt();
        sc.nextLine();

        boolean isValid = deliveredOrders.stream().anyMatch(o -> o.orderId() == orderId);
        if (!isValid) {
            IO.println("Invalid Order ID. Only your DELIVERED orders can be reviewed.");
            return;
        }

        IO.println("Enter rating (1.0 to 5.0): ");
        double rating = sc.nextDouble();
        sc.nextLine();
        IO.println("Enter review text: ");
        String reviewText = sc.nextLine();

        customerDao.writeOrderReview(customerId, orderId, rating, reviewText);
    }
}