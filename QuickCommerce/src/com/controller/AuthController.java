package com.controller;

import com.dao.AuthDao;
import com.dao.impl.AuthDaoImpl;
import com.enums.Role;
import com.exception.InvalidCredentialsException;
import com.model.Address;
import com.model.Contact;
import com.model.Customer;
import com.model.User;

import java.util.Scanner;

public class AuthController {
    AuthDao authDao = new AuthDaoImpl();
    Scanner sc = new Scanner(System.in);
    ManagerController managerController = new ManagerController();
    CustomerController customerController = new CustomerController();
    RiderController riderController = new RiderController();

    public void displayMenu() {
        IO.println("----------QUICK COMMERCE LOGIN------------");
        IO.println("1 to Login");
        IO.println("2 to SignUp");
        IO.println("0 to Exit");
        IO.println("------------------------------------------");
    }

    public void login() {
        IO.println("Username:");
        String username = sc.next();
        IO.println("Password:");
        String password = sc.next();
        try {
            Role role = authDao.login(username, password);
            IO.println("Welcome " + username);
            switch (role) {
                case MANAGER -> managerController.showManagerMenu();
                case CUSTOMER -> customerController.showCustomerMenu(username);
                case RIDER -> riderController.showRiderMenu(username);
            }
        } catch (InvalidCredentialsException e) {
            IO.println(e.getMessage());
        }
    }

    public void signUp() {
        IO.println("Select Role to SignUp:");
        IO.println("1. Customer");
        IO.println("2. Store Manager");
        IO.println("3. Rider");
        int choice = sc.nextInt();
        sc.nextLine(); // consume newline

        IO.println("Enter name: ");
        String name = sc.nextLine();
        IO.println("Enter username: ");
        String username = sc.nextLine();
        IO.println("Enter password: ");
        String password = sc.nextLine();
        IO.println("Enter primary contact: ");
        String phone = sc.nextLine();
        IO.println("Enter main email: ");
        String email = sc.nextLine();

        switch (choice) {
            case 1 -> {
                IO.println("Enter street: ");
                String street = sc.nextLine();
                IO.println("Enter city: ");
                String city = sc.nextLine();
                IO.println("Enter state: ");
                String state = sc.nextLine();
                IO.println("Enter pincode: ");
                String pincode = sc.nextLine();

                User user = new User(username, password, Role.CUSTOMER, true);
                Contact contact = new Contact();
                contact.setPrimaryContact(phone);
                contact.setMainEmail(email);

                Address address = new Address();
                address.setStreet(street);
                address.setCity(city);
                address.setState(state);
                address.setPincode(pincode);

                Customer customer = new Customer();
                customer.setName(name);
                customer.setUser(user);
                customer.setContact(contact);
                customer.setAddress(address);

                authDao.customerSignUp(customer);
            }
            case 2 -> {
                IO.println("Enter Dark Store ID (e.g., 1): ");
                int darkStoreId = sc.nextInt();
                sc.nextLine();
                authDao.managerSignUp(username, password, phone, email, name, darkStoreId);
            }
            case 3 -> {
                IO.println("Enter Vehicle Number: ");
                String vehicleNumber = sc.nextLine();
                IO.println("Enter Dark Store ID (e.g., 1): ");
                int darkStoreId = sc.nextInt();
                sc.nextLine();
                authDao.riderSignUp(username, password, phone, email, name, vehicleNumber, darkStoreId);
            }
            default -> IO.println("Invalid role selection.");
        }
    }
}