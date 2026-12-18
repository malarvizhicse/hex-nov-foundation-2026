package com.dto;
import java.time.LocalDate;

public record EnrolledCourseDto(
        int learnerId,
        String learnerName,
        int courseId,
        String courseName,
        double fee,
        String dateOfEnroll,
        double amountPaid
) {}
