package com.dao.impl;

import com.dao.InstructorDao;
import com.dto.CourseDto;
import com.repository.InstructorRepository;

import java.util.List;

public class InstructorDaoImpl implements InstructorDao {
    InstructorRepository instructorRepository = new InstructorRepository();

    @Override
    public List<CourseDto> getCoursesByInstructorUsername(String username) {
        return instructorRepository.getCoursesByInstructorUsername(username);
    }

    @Override
    public void updateInstructorProfile(String username, String newPhone, String newEmail) {
        instructorRepository.updateInstructorProfile(username, newPhone, newEmail);
    }
}