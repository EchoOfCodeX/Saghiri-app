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

    private Long id;
    private String firstName;
    private String lastName;
    private Gender gender;
    private LocalDate birthDate;

    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;


    // Parent information
    private Long parentId;
  //  private String parentName;
    //private String email;

    // Calculated fields
    private Integer ageInMonths;
    private Integer ageInDays;
    private String ageDescription;

    private Double latestTemperature;  // آخر قراءة حرارة محفوظة (إذا موجودة)
    private Integer latestHeartRate;   // آخر قراءة نبض محفوظة (إذا موجودة)
    private LocalDateTime lastRecordedAt; // وقت آخر تسجيل

    private Integer totalHealthRecords;   // عدد السجلات
    private String lastCheckupDate;       // تاريخ آخر فحص
    private Integer totalVaccines;       // إجمالي اللقاحات
    private Integer completedVaccines;   // المكتملة
    private Integer overdueVaccines;     // المتأخرة
    private Integer activeReminders;     // عدد التذكيرات النشط}
}
