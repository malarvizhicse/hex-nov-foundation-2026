package com.controller;

import com.dao.InstructorDao;
import com.dao.impl.InstructorDaoImpl;
import com.dto.CourseDto;

import java.util.List;
import java.util.Scanner;

public class InstructorController {
    Scanner sc = new Scanner(System.in);
    InstructorDao instructorDao = new InstructorDaoImpl();
    private final String loggedInUsername;

    public InstructorController(String loggedInUsername) {
        this.loggedInUsername = loggedInUsername;
    }

    public void process() {
        while (true) {
            IO.println("----------- Instructor Dashboard -----------");
            IO.println("1. Show My Courses");
            IO.println("2. Edit My Profile (Email & Contact)");
            IO.println("0. Exit");
            IO.println("--------------------------------------------");
            int input = sc.nextInt();
            if (input == 0) break;

            switch (input) {
                case 1 -> {
                    List<CourseDto> courses = instructorDao.getCoursesByInstructorUsername(loggedInUsername);
                    if (courses.isEmpty()) {
                        IO.println("You are not assigned to any courses yet.");
                    } else {
                        courses.forEach(System.out::println);
                    }
                }
                case 2 -> {
                    while (true) {
                        IO.println("-------- EDIT INSTRUCTOR PROFILE --------");
                        IO.println("1. Update Contact Number");
                        IO.println("2. Update Email");
                        IO.println("3. Back");
                        int choice = sc.nextInt();
                        sc.nextLine(); // clear buffer after nextInt()
                        if (choice == 3) break;

                        switch (choice) {
                            case 1 -> {
                                IO.println("Enter new contact number:");
                                String newPhone = sc.nextLine().trim();
                                instructorDao.updateInstructorProfile(loggedInUsername, newPhone, null);
                            }
                            case 2 -> {
                                IO.println("Enter new email:");
                                String newEmail = sc.nextLine().trim();
                                instructorDao.updateInstructorProfile(loggedInUsername, null, newEmail);
                            }
                            default -> IO.println("Invalid input");
                        }
                    }
                }
                default -> IO.println("Invalid input");
            }
        }
    }
}