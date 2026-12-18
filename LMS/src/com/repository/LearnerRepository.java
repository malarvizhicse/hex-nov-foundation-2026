package com.repository;

import com.dto.EnrolledCourseDto;
import com.utility.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class LearnerRepository {

    public List<EnrolledCourseDto> getAllEnrolledCourses() {
        List<EnrolledCourseDto> list = new ArrayList<>();

        try (Connection con = DBConnection.dbConnect()) {
            String sql = """
                    select l.id as learner_id,
                    l.name as learner_name,
                    c.id as course_id,
                    c.name as course_name,
                    c.fee as fee,
                    lc.date_of_enroll as date_of_enroll,
                    lc.amount_paid as amount_paid
                    from learner_course lc
                    JOIN learner l ON lc.learner_id = l.id
                    JOIN course c ON lc.course_id = c.id
                    """;

            PreparedStatement stmt = con.prepareStatement(sql);
            ResultSet rst = stmt.executeQuery();
            while (rst.next()) {
                EnrolledCourseDto dto = new EnrolledCourseDto(
                        rst.getInt("learner_id"),
                        rst.getString("learner_name"),
                        rst.getInt("course_id"),
                        rst.getString("course_name"),
                        rst.getDouble("fee"),
                        rst.getString("date_of_enroll"),
                        rst.getDouble("amount_paid")
                );
                list.add(dto);
            }
        } catch (SQLException e) {
            System.out.println("Operation denied");
            e.printStackTrace();
        }
        return list;
    }

    public List<EnrolledCourseDto> getEnrolledCoursesByUsername(String username) {
        List<EnrolledCourseDto> list = new ArrayList<>();
        String sql = """
                select l.id as learner_id,
                l.name as learner_name,
                c.id as course_id,
                c.name as course_name,
                c.fee as fee,
                lc.date_of_enroll as date_of_enroll,
                lc.amount_paid as amount_paid
                from learner_course lc
                JOIN learner l ON lc.learner_id = l.id
                JOIN user u ON l.user_id = u.id
                JOIN course c ON lc.course_id = c.id
                WHERE u.username = ?
                """;

        try (Connection con = DBConnection.dbConnect();
             PreparedStatement stmt = con.prepareStatement(sql)) {

            stmt.setString(1, username);
            ResultSet rst = stmt.executeQuery();
            while (rst.next()) {
                EnrolledCourseDto dto = new EnrolledCourseDto(
                        rst.getInt("learner_id"),
                        rst.getString("learner_name"),
                        rst.getInt("course_id"),
                        rst.getString("course_name"),
                        rst.getDouble("fee"),
                        rst.getString("date_of_enroll"),
                        rst.getDouble("amount_paid")
                );
                list.add(dto);
            }
        } catch (SQLException e) {
            System.out.println("Operation denied");
            e.printStackTrace();
        }
        return list;
    }

    public void enrollCourse(int learnerId, int courseId, double amountPaid, String coupon) {
        try (Connection con = DBConnection.dbConnect()) {
            String sql = "{call enroll_course(?,?,?,?)}";
            CallableStatement cstmt = con.prepareCall(sql);
            cstmt.setInt(1, learnerId);
            cstmt.setInt(2, courseId);
            cstmt.setDouble(3, amountPaid);
            cstmt.setString(4, coupon);
            cstmt.executeUpdate();
            System.out.println("Enrolled sucessfully");
        } catch (SQLException e) {
            System.out.println("Enrollment failed");
        }
    }

    public void updateLearnerProfile(String username, String newName, String newPhone, String newEmail) {
        String sql = """
                UPDATE learner l
                JOIN user u ON l.user_id = u.id
                LEFT JOIN contact c ON l.contact_id = c.id
                SET l.name = COALESCE(?, l.name),
                    c.primary_contact = COALESCE(?, c.primary_contact),
                    c.main_email = COALESCE(?, c.main_email)
                WHERE u.username = ?
                """;

        try (Connection con = DBConnection.dbConnect();
             PreparedStatement pstmt = con.prepareStatement(sql)) {

            pstmt.setString(1, newName);
            pstmt.setString(2, newPhone);
            pstmt.setString(3, newEmail);
            pstmt.setString(4, username);

            if (pstmt.executeUpdate() > 0) {
                if (newName != null) System.out.println("Name updated successfully.");
                else if (newPhone != null) System.out.println("Phone number updated successfully.");
                else if (newEmail != null) System.out.println("Email updated successfully.");
            } else {
                System.out.println("Learner record not found.");
            }
        } catch (SQLException e) {
            System.out.println("Profile update failed: " + e.getMessage());
        }
    }
}