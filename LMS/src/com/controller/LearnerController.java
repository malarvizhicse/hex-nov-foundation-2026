package com.controller;

import com.dao.LearnerDao;
import com.dao.impl.LearnerDaoImpl;
import com.dto.CourseDto;
import com.dto.CourseInstructorStatDto;
import com.dto.EnrolledCourseDto;

import java.util.List;
import java.util.Map;
import java.util.Scanner;

public class LearnerController {
    Scanner sc = new Scanner(System.in);
    LearnerDao learnerDao = new LearnerDaoImpl();
    private final String loggedInUsername;

    public LearnerController(String loggedInUsername) {
        this.loggedInUsername = loggedInUsername;
    }

    public void process() {
        while (true) {
            IO.println("--------------Learner Dashboard-----------");
            IO.println("1 to see all enrolled courses"); // done
            IO.println("2 to enroll in a course");
            IO.println("3. View Courses by Instructor"); // done
            IO.println("4. View Courses & Instructor Stat"); // done
            IO.println("5. Update My Profile");
            IO.println("6. Exit");
            IO.println("------------------------------------------");
            int input = sc.nextInt();
            if (input == 6 || input == 0) break;

            switch (input) {
                case 1 -> {
                    List<EnrolledCourseDto> enrolledCourses = learnerDao.getEnrolledCoursesByUsername(loggedInUsername);
                    if (enrolledCourses.isEmpty()) {
                        IO.println("You are not enrolled in any courses yet.");
                    } else {
                        enrolledCourses.forEach(System.out::println);
                    }
                }
                case 2 -> {
                    IO.println("Enter Learner Id: ");
                    int learnerId = sc.nextInt();
                    IO.println("Enter Course ID:");
                    int courseId = sc.nextInt();
                    IO.println("Enter Amount paid: ");
                    double amountPaid = sc.nextDouble();
                    IO.println("Enter Coupon (or NONE) : ");
                    String couponInput = sc.next();
                    String coupon = couponInput.equalsIgnoreCase("NONE") ? null : couponInput;
                    learnerDao.enroll_course(learnerId, courseId, amountPaid, coupon);
                }

                case 3 -> {
                    Map<String, List<CourseDto>> map = learnerDao.viewCoursesByInstructorV1();
                    for (String key : map.keySet()) { // key is instructor_name
                        IO.println("Instructor: " + key.toUpperCase());
                        List<CourseDto> list = map.get(key);
                        IO.println("--courses taught by instructor " + key);
                        list.forEach(System.out::println);
                    }
                }
                case 4 -> {
                    List<CourseInstructorStatDto> listDto = learnerDao.viewCoursesByInstructorV2();
                    listDto.forEach(System.out::println);
                }
                case 5 -> {
                    while (true) {
                        IO.println("---------- UPDATE MY PROFILE ----------");
                        IO.println("1. Update Name");
                        IO.println("2. Update Phone Number");
                        IO.println("3. Update Email");
                        IO.println("4. Back");
                        int choice = sc.nextInt();
                        sc.nextLine(); // clear buffer after nextInt()

                        if (choice == 4) break;

                        switch (choice) {
                            case 1 -> {
                                IO.println("Enter new name:");
                                String newName = sc.nextLine().trim();
                                learnerDao.updateLearnerProfile(loggedInUsername, newName, null, null);
                            }
                            case 2 -> {
                                IO.println("Enter new phone number:");
                                String newPhone = sc.nextLine().trim();
                                learnerDao.updateLearnerProfile(loggedInUsername, null, newPhone, null);
                            }
                            case 3 -> {
                                IO.println("Enter new email:");
                                String newEmail = sc.nextLine().trim();
                                learnerDao.updateLearnerProfile(loggedInUsername, null, null, newEmail);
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