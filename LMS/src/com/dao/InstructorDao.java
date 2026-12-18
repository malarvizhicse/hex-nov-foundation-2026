package com.dao;

import com.dto.CourseDto;
import java.util.List;

public interface InstructorDao {
    List<CourseDto> getCoursesByInstructorUsername(String username);
    void updateInstructorProfile(String username, String newPhone, String newEmail);
}