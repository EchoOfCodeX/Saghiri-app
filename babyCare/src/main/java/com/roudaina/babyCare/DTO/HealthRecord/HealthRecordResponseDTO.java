package com.roudaina.babyCare.DTO.HealthRecord;


import com.roudaina.babyCare.Enum.HeartRateStatus;
import com.roudaina.babyCare.Enum.TemperatureStatus;
import lombok.*;
//import org.apache.tomcat.util.http.parser.HttpHeaderParser;

//import java.math.BigDecimal;

import java.time.LocalDateTime;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class HealthRecordResponseDTO {


    private Long id;
    private LocalDateTime recordedAt;
    private Double temperature;
    private Integer heartRate;
    private String healthAlert;
    private String notes;
   // private String  babyName;
    private Long babyId;
    private TemperatureStatus temperatureStatus; // Normal, High, Low
    private HeartRateStatus heartRateStatus;   // Normal, High, Low
    private LocalDateTime createdAt;
   // private LocalDateTime updatedAt;
}
