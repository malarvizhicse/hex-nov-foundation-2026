package com.controller;

import com.dao.AdminDao;
import com.dao.impl.AdminDaoImpl;
import com.dto.CourseDto;
import com.dto.InstructorDto;
import com.dto.LearnerDto;
import com.enums.Role;
import com.model.Address;
import com.model.Contact;
import com.model.Instructor;
import com.model.User;

import java.util.List;
import java.util.Scanner;

public class AdminController {

    Scanner sc = new Scanner(System.in);
    AdminDao adminDao = new AdminDaoImpl();

    public void displayMenu() {
        IO.println("----------ADMIN------------");
        IO.println("1 to onboard instructor"); //-- u guys do it
        IO.println("2 to view course info"); // done
        IO.println("3 to view learner info"); // done
        IO.println("4 to view instructor info");//-- u guys do it
        IO.println("5 to view course info for specific department"); // done
        IO.println("6 to view course info with sorting options");
        IO.println("7 to delete learner");
        IO.println("0 to Exit");
        IO.println("---------------------------");
    }

    public void instructorSignUp() {
        IO.println("Enter name: ");
        String name = sc.next();
        IO.println("Enter salary: ");
        double salary = sc.nextDouble();
        IO.println("Enter username: ");
        String username = sc.next();
        IO.println("Enter password: ");
        String password = sc.next();
        IO.println("Enter primary contact: ");
        String phone = sc.next();
        IO.println("Enter main email: ");
        String email = sc.next();
        IO.println("Enter city: ");
        String city = sc.next();
        IO.println("Enter state: ");
        String state = sc.next();

        User user = new User(username, password, Role.INSTRUCTOR, true);
        Contact contact = new Contact();
        contact.setPrimaryContact(phone);
        contact.setPrimaryEmail(email);

        Address address = new Address();
        address.setCity(city);
        address.setState(state);

        Instructor instructor = new Instructor();
        instructor.setName(name);
        instructor.setSalary(salary);
        instructor.setUser(user);
        instructor.setContact(contact);
        instructor.setAddress(address);

        adminDao.instructorSignUp(instructor);
        IO.println("Instructor onboarded successfully!");
    }

    public List<CourseDto> getCoursesInfo() {
        return adminDao.getCourseInfo();
    }

    public List<LearnerDto> getLearnerInfo() {
        return adminDao.getLearnerInfo();
    }

    public List<CourseDto> getCourseInfoByDepartment() {
        return adminDao.getCourseInfoByDepartment();
    }

    public List<CourseDto> getCourseInfoWithSorting() {
        return adminDao.getCourseInfoWithSorting();
    }

    public List<InstructorDto> getInstructorInfo() {
        return adminDao.getInstructorInfo();
    }

    public void deleteLearner() {
        IO.println("Enter Learner ID to delete: ");
        int learnerId = sc.nextInt();
        adminDao.deleteLearner(learnerId);
    }
}