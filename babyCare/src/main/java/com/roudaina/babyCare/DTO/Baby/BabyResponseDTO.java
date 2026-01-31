package com.roudaina.babyCare.DTO.Baby;

import com.roudaina.babyCare.DTO.HealthRecord.HealthRecordResponseDTO;
import com.roudaina.babyCare.DTO.MedicalReminder.MedicalReminderResponseDTO;
import com.roudaina.babyCare.DTO.VaccineSchedule.VaccineScheduleResponseDTO;
import com.roudaina.babyCare.Enum.Gender;
import lombok.*;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class BabyResponseDTO {

    private Long babyId;
    private String babyName;
    private Gender gender;
    private LocalDate birthDate;

    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;



    // Parent information
    private Long parentId;
    private String parentName;
    private String email;

    // Calculated fields
    private Integer ageInMonths;
    private Integer ageInDays;
    private String ageDescription;
    // ......................................هاذو نحتاج نضيفهم باش نعرض درجة حراري الطفل وووو

    private List<HealthRecordResponseDTO> healthRecords;
    private List<VaccineScheduleResponseDTO> vaccineSchedules;
    private List<MedicalReminderResponseDTO> medicalReminders;
}

