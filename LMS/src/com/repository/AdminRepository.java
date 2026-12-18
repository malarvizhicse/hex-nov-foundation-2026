package com.repository;

import com.dto.CourseDto;
import com.dto.CourseInstructorStatDto;
import com.dto.InstructorDto;
import com.dto.LearnerDto;
import com.model.Address;
import com.model.Contact;
import com.model.Instructor;
import com.model.User;
import com.utility.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class AdminRepository {

    public void instructorSignUp(Instructor instructor) throws SQLException {
        Connection con = DBConnection.dbConnect();
        try {
            con.setAutoCommit(false);

            String sql = "insert into user(username,password, role, is_active) " +
                    "values (?, ?, ?, ?)";
            PreparedStatement pstmt = con.prepareStatement(sql, PreparedStatement.RETURN_GENERATED_KEYS);
            User user = instructor.getUser();
            pstmt.setString(1, user.getUsername());
            pstmt.setString(2, user.getPassword());
            pstmt.setString(3, user.getRole().toString());
            pstmt.setBoolean(4, user.isActive());
            pstmt.executeUpdate();
            ResultSet rst = pstmt.getGeneratedKeys();
            rst.next();
            long userId = rst.getInt(1);

            sql = "insert into contact(primary_contact, main_email) " +
                    "values (?, ?)";
            pstmt = con.prepareStatement(sql, PreparedStatement.RETURN_GENERATED_KEYS);
            Contact contact = instructor.getContact();
            pstmt.setString(1, contact.getPrimaryContact());
            pstmt.setString(2, contact.getPrimaryEmail());
            pstmt.executeUpdate();
            rst = pstmt.getGeneratedKeys();
            rst.next();
            long contactId = rst.getInt(1);

            sql = "insert into address(city, state) " +
                    "values (?, ?)";
            pstmt = con.prepareStatement(sql, PreparedStatement.RETURN_GENERATED_KEYS);
            Address address = instructor.getAddress();
            pstmt.setString(1, address.getCity());
            pstmt.setString(2, address.getState());
            pstmt.executeUpdate();
            rst = pstmt.getGeneratedKeys();
            rst.next();
            long addressId = rst.getInt(1);

            sql = "insert into instructor(name, salary, user_id, contact_id, address_id) " +
                    "values (?, ?, ?, ?, ?)";
            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, instructor.getName());
            pstmt.setDouble(2, instructor.getSalary());
            pstmt.setLong(3, userId);
            pstmt.setLong(4, contactId);
            pstmt.setLong(5, addressId);
            pstmt.executeUpdate();

            con.commit();
        } catch (SQLException e) {
            con.rollback();
            throw new RuntimeException(e.getMessage());
        }
    }

    public List<CourseDto> getCourseInfo() {
        List<CourseDto> list = new ArrayList<>();
        try (Connection con = DBConnection.dbConnect()) {
            String sql = """
                    select c.id as course_id,
                    c.name as course_name,
                    c.fee,
                    i.name as instructor_name,
                    d.name as department_name
                    from course c
                    JOIN instructor i ON c.instructor_id = i.id
                    JOIN department d ON c.department_id = d.id
                    """;

            PreparedStatement stmt = con.prepareStatement(sql);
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
            System.out.println("Operation denied");
        }
        return list;
    }

    public List<LearnerDto> getLearnerInfo() {
        List<LearnerDto> list = new ArrayList<>();

        try (Connection con = DBConnection.dbConnect()) {
            String sql = """
                    select l.id as id,
                    l.name as name,
                    u.username as username,
                    c.main_email as email,
                    coalesce(a.city , 'Not Provided') as city
                    from learner l
                    LEFT JOIN user u ON l.user_id = u.id
                    LEFT JOIN contact c ON l.contact_id = c.id
                    LEFT JOIN address a ON l.address_id = a.id;
                    """;
            PreparedStatement stmt = con.prepareCall(sql);
            ResultSet rst = stmt.executeQuery();
            while (rst.next()) {
                LearnerDto dto = new LearnerDto(
                        rst.getInt("id"),
                        rst.getString("name"),
                        rst.getString("username"),
                        rst.getString("email"),
                        rst.getString("city")
                );
                list.add(dto);
            }
        } catch (SQLException e) {
            System.out.println("Operation denied");
            e.printStackTrace();
        }
        return list;
    }

    public List<InstructorDto> getInstructorInfo() {
        List<InstructorDto> list = new ArrayList<>();

        try (Connection con = DBConnection.dbConnect()) {
            String sql = """
                    select i.id as id,
                    i.name as name,
                    i.salary as salary,
                    u.username as username,
                    c.main_email as email,
                    coalesce(a.city, 'Not Provided') as city
                    from instructor i
                    LEFT JOIN user u ON i.user_id = u.id
                    LEFT JOIN contact c ON i.contact_id = c.id
                    LEFT JOIN address a ON i.address_id = a.id
                    """;

            PreparedStatement stmt = con.prepareStatement(sql);
            ResultSet rst = stmt.executeQuery();
            while (rst.next()) {
                InstructorDto dto = new InstructorDto(
                        rst.getInt("id"),
                        rst.getString("name"),
                        rst.getDouble("salary"),
                        rst.getString("username"),
                        rst.getString("email"),
                        rst.getString("city")
                );
                list.add(dto);
            }
        } catch (SQLException e) {
            System.out.println("Operation denied");
            e.printStackTrace();
        }
        return list;
    }

    public List<CourseInstructorStatDto> getCourseInstructorStat() {
        List<CourseInstructorStatDto> list = new ArrayList<>();

        try (Connection con = DBConnection.dbConnect()) {
            String sql = """
                    select i.name, count(c.id) as num_of_courses
                    from course c
                    JOIN instructor i ON c.instructor_id = i.id
                    group by i.name
                    """;
            PreparedStatement stmt = con.prepareStatement(sql);
            ResultSet rst = stmt.executeQuery();
            while (rst.next()) {
                CourseInstructorStatDto dto = new CourseInstructorStatDto(
                        rst.getString("name"),
                        rst.getInt("num_of_courses")
                );
                list.add(dto);
            }
        } catch (Exception e) {
            e.printStackTrace();
            System.out.println(e.getMessage());
        }
        return list;
    }

    public void deleteLearner(int learnerId) {
        String deleteReviewsSql = "DELETE FROM review WHERE learner_id = ?";
        String deleteEnrollmentsSql = "DELETE FROM learner_course WHERE learner_id = ?";
        String deleteUserSql = """
                DELETE u FROM user u
                JOIN learner l ON l.user_id = u.id
                WHERE l.id = ? AND u.role = 'LEARNER'
                """;

        try (Connection con = DBConnection.dbConnect()) {
            con.setAutoCommit(false);
            try (PreparedStatement pstmt1 = con.prepareStatement(deleteReviewsSql);
                 PreparedStatement pstmt2 = con.prepareStatement(deleteEnrollmentsSql);
                 PreparedStatement pstmt3 = con.prepareStatement(deleteUserSql)) {

                pstmt1.setInt(1, learnerId);
                pstmt1.executeUpdate();

                pstmt2.setInt(1, learnerId);
                pstmt2.executeUpdate();

                pstmt3.setInt(1, learnerId);
                if (pstmt3.executeUpdate() > 0) {
                    con.commit();
                    System.out.println("Learner deleted successfully!");
                } else {
                    con.rollback();
                    System.out.println("Learner ID not found.");
                }
            } catch (SQLException e) {
                con.rollback();
                System.out.println("Delete failed: " + e.getMessage());
            }
        } catch (SQLException e) {
            System.out.println("Delete failed: " + e.getMessage());
        }
    }
}