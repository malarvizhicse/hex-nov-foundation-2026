package com.controller;

import com.dao.RiderDao;
import com.dao.impl.RiderDaoImpl;
import com.dto.RiderOrderDto;

import java.util.List;
import java.util.Scanner;

public class RiderController {

    private final RiderDao riderDao = new RiderDaoImpl();
    private final Scanner sc = new Scanner(System.in);

    public void showRiderMenu(String username) {
        int riderId = riderDao.getRiderIdByUsername(username);
        if (riderId == -1) {
            IO.println("Could not load rider account. Returning to main menu.");
            return;
        }

        int choice;
        do {
            String status = riderDao.isRiderAvailable(riderId) ? "AVAILABLE" : "BUSY / OFFLINE";
            IO.println("\n===== RIDER MENU (" + username + " | " + status + ") =====");
            IO.println("1. View Available / Assigned Orders");
            IO.println("2. Accept Order (Mark Out for Delivery)");
            IO.println("3. Mark Order as Delivered");
            IO.println("4. Toggle Availability");
            IO.println("0. Logout");
            IO.println("Enter choice: ");
            choice = sc.nextInt();
            sc.nextLine(); // consume newline

            switch (choice) {
                case 1 -> viewOrders(riderId);
                case 2 -> acceptOrder(riderId);
                case 3 -> markDelivered(riderId);
                case 4 -> riderDao.toggleAvailability(riderId);
                case 0 -> IO.println("Logging out from Rider menu...");
                default -> IO.println("Invalid choice. Try again.");
            }
        } while (choice != 0);
    }

    private void viewOrders(int riderId) {
        List<RiderOrderDto> orders = riderDao.getAvailableAndAssignedOrders(riderId);
        if (orders.isEmpty()) {
            IO.println("No open or assigned orders right now.");
            return;
        }
        IO.println("\n--- Available & Assigned Orders ---");
        orders.forEach(o -> IO.println(
                "Order ID: " + o.orderId()
                        + " | Customer: " + o.customerName()
                        + " | Phone: " + o.phone()
                        + " | Address: " + o.deliveryAddress()
                        + " | Amount: Rs." + o.finalAmount()
                        + " | Status: " + o.orderStatus()
                        + " | Assigned: " + (o.riderId() == null ? "UNASSIGNED" : "YOU")
        ));
    }

    private void acceptOrder(int riderId) {
        if (!riderDao.isRiderAvailable(riderId)) {
            IO.println("You are currently BUSY / OFFLINE. Toggle availability (Option 4) to accept new orders.");
            return;
        }
        viewOrders(riderId);
        IO.println("Enter Order ID to accept: ");
        int orderId = sc.nextInt();
        sc.nextLine();
        riderDao.acceptOrder(orderId, riderId);
    }

    private void markDelivered(int riderId) {
        viewOrders(riderId);
        IO.println("Enter Order ID to mark as DELIVERED: ");
        int orderId = sc.nextInt();
        sc.nextLine();
        riderDao.markOrderDelivered(orderId, riderId);
    }
}