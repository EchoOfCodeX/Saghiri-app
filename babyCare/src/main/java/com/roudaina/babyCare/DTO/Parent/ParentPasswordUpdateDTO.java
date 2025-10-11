package com.roudaina.babyCare.DTO.Parent;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.*;


@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ParentPasswordUpdateDTO {

    @NotBlank(message = "Old password is required")
    private String oldPassword;

    @NotBlank(message = "New password is required")
    @Size(min = 6, message = "New password must be at least 6 characters long")
    private String newPassword;



    //هاذي راح نضيفها فقط لحل المشكل الموجود في parent service

    public String getNewPassword() {
        return newPassword;
    }

    public void setNewPassword(String newPassword) {
        this.newPassword = newPassword;
    }


   public String getOldPassword(){
        return newPassword;
    }
    //هنا حبيت نضيف oldpassword


    public void setOldPassword(String oldPassword) {
        this.oldPassword = oldPassword;
    }
    public void getOldPassword(){
        return newPassword;
    }

}
