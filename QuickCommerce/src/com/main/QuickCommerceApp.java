package com.main;

import com.controller.AuthController;
import java.util.Scanner;

public class QuickCommerceApp {
    void main() {
        Scanner sc = new Scanner(System.in);
        AuthController authController = new AuthController();
        while (true) {
            authController.displayMenu();
            int input = sc.nextInt();
            if (input == 0)
                break;
            switch (input) {
                case 1 -> authController.login();
                case 2 -> authController.signUp();
                default -> IO.println("Invalid input, try again");
            }
        }
        sc.close();
    }
}