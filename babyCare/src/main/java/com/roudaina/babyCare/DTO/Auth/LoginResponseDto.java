package com.roudaina.babyCare.DTO.Auth;
import com.roudaina.babyCare.DTO.Parent.ParentResponseDTO;
import jakarta.validation.constraints.*;
import lombok.*;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class LoginResponseDto {

    private String accessToken;
    private String refreshToken;
    @Builder.Default// أبقيت @Builder.Default على tokenType لتكون القيمة الافتراضية "Bearer" عند استعمال Builder
    private String tokenType = "Bearer";
    private Long expiresIn;
    private ParentResponseDTO parent;



}
