package com.repository;

import com.dto.CourseDto;
import com.utility.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class InstructorRepository {

    public List<CourseDto> getCoursesByInstructorUsername(String username) {
        List<CourseDto> list = new ArrayList<>();
        String sql = """
                SELECT c.id AS course_id,
                       c.name AS course_name,
                       c.fee,
                       i.name AS instructor_name,
                       d.name AS department_name
                FROM course c
                JOIN instructor i ON c.instructor_id = i.id
                JOIN user u ON i.user_id = u.id
                JOIN department d ON c.department_id = d.id
                WHERE u.username = ?
                """;

        try (Connection con = DBConnection.dbConnect();
             PreparedStatement stmt = con.prepareStatement(sql)) {

            stmt.setString(1, username);
            ResultSet rst = stmt.executeQuery();
            while (rst.next()) {
                CourseDto dto = new CourseDto(
                        rst.getInt("course_id"),
                        rst.getString("course_name"),
                        rst.getDouble("fee"),
                        rst.getString("instructor_name"),
                        rst.getString("department_name")
                );
                list.add(dto);
            }
        } catch (SQLException e) {
            System.out.println("Operation denied: " + e.getMessage());
        }
        return list;
    }

    public void updateInstructorProfile(String username, String newPhone, String newEmail) {
        String sql = """
                UPDATE instructor i
                JOIN user u ON i.user_id = u.id
                LEFT JOIN contact c ON i.contact_id = c.id
                SET c.primary_contact = COALESCE(?, c.primary_contact),
                    c.main_email = COALESCE(?, c.main_email)
                WHERE u.username = ?
                """;

        try (Connection con = DBConnection.dbConnect();
             PreparedStatement pstmt = con.prepareStatement(sql)) {

            pstmt.setString(1, newPhone);
            pstmt.setString(2, newEmail);
            pstmt.setString(3, username);

            if (pstmt.executeUpdate() > 0) {
                if (newPhone != null) {
                    System.out.println("Contact number updated successfully.");
                } else if (newEmail != null) {
                    System.out.println("Email updated successfully.");
                }
            } else {
                System.out.println("Instructor record not found.");
            }
        } catch (SQLException e) {
            System.out.println("Profile update failed: " + e.getMessage());
        }
    }
}