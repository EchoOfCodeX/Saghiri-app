package com.roudaina.babyCare.DTO.HealthRecord;

import com.roudaina.babyCare.Enum.HeartRateStatus;
import com.roudaina.babyCare.Enum.TemperatureStatus;
import jakarta.persistence.Column;
import jakarta.validation.constraints.*;
import lombok.*;
import java.time.LocalDateTime;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class HealthRecordRequestDTO {



    @NotNull(message = "Recorded time is required")
    private LocalDateTime recordedAt;

    @DecimalMin(value = "30.0", message = "Temperature must be greater than 30°C")
    @DecimalMax(value = "45.0", message = "Temperature must be less than 45°C")
    private Double temperature;

    @Min(value = 50, message = "Heart rate must be greater than 50")
    @Max(value = 200, message = "Heart rate must be less than 200")
    private Integer heartRate;

    @Size(max = 1000, message = "Notes must be less than 1000 characters")
    private String notes;


    @NotNull(message = "Baby ID is required")
    private Long babyId;

}
