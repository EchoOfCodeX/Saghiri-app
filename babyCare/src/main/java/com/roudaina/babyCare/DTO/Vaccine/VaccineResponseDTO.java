package com.roudaina.babyCare.DTO.Vaccine;


import com.roudaina.babyCare.DTO.VaccineSchedule.VaccineScheduleResponseDTO;
import lombok.*;

import java.time.LocalDateTime;
import java.util.List;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class VaccineResponseDTO {


    private Long id;

    private String name;

    private String description;

    private Integer requiredDoses;

    private LocalDateTime createdAt;


///
    private Integer recommendedAgeMonths;

}
