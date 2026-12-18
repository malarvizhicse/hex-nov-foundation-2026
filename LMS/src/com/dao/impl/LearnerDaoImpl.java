package com.dao.impl;

import com.dao.LearnerDao;
import com.dto.CourseDto;
import com.dto.CourseInstructorStatDto;
import com.dto.EnrolledCourseDto;
import com.repository.AdminRepository;
import com.repository.LearnerRepository;

import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

public class LearnerDaoImpl implements LearnerDao {
    AdminRepository adminRepository = new AdminRepository();
    LearnerRepository learnerRepository = new LearnerRepository();

    @Override
    public Map<String, List<CourseDto>> viewCoursesByInstructorV1() { // group by using streams
        List<CourseDto> listCourses = adminRepository.getCourseInfo();

        return listCourses.stream()
                .collect(Collectors.groupingBy(CourseDto::instructorName));
    }

    @Override
    public List<CourseInstructorStatDto> viewCoursesByInstructorV2() { // group by using SQL
        List<CourseInstructorStatDto> list = adminRepository.getCourseInstructorStat();
        return list;
    }

    // call enroll proc
    @Override
    public void enroll_course(int learnerId, int courseId, double amountPaid, String coupon) {
        learnerRepository.enrollCourse(learnerId, courseId, amountPaid, coupon);
    }

    // one update sql method to update learner profile
    @Override
    public void updateLearnerProfile(String username, String newName, String newPhone, String newEmail) {
        learnerRepository.updateLearnerProfile(username, newName, newPhone, newEmail);
    }

    @Override
    public List<EnrolledCourseDto> getEnrolledCoursesByUsername(String username) {
        return learnerRepository.getEnrolledCoursesByUsername(username);
    }
}