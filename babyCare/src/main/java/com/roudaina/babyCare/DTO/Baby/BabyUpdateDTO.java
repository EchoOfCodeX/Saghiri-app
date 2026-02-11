package com.roudaina.babyCare.DTO.Baby;

import com.roudaina.babyCare.Enum.Gender;
import jakarta.validation.constraints.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDate;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class BabyUpdateDTO {




    @Size(max = 100, message = "Name must be less than 100 characters")
    private String firstName;

    @Size(max = 100, message = "Name must be less than 100 characters")
    private String lastName;
    @NotNull(message = "Date of birth must be in the past ")
    private LocalDate birthDate;

    @NotBlank(message = "(MALE/FEMALE)")
    private Gender gender;
}
