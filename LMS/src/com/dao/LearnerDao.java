package com.dao;

import com.dto.CourseDto;
import com.dto.CourseInstructorStatDto;
import com.dto.EnrolledCourseDto;

import java.util.List;
import java.util.Map;

public interface LearnerDao {
    Map<String, List<CourseDto>> viewCoursesByInstructorV1();
    List<CourseInstructorStatDto> viewCoursesByInstructorV2();

    void enroll_course(int learnerId, int courseId, double amountPaid, String coupon);
    void updateLearnerProfile(String username, String newName, String newPhone, String newEmail);
    List<EnrolledCourseDto> getEnrolledCoursesByUsername(String username);
}