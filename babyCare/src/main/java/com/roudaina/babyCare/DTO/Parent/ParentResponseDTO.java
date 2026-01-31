package com.roudaina.babyCare.DTO.Parent;

import com.roudaina.babyCare.DTO.Baby.BabyResponseDTO;
import lombok.*;

import java.time.LocalDateTime;
import java.util.List;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ParentResponseDTO {


    private Long parentId;
    private String name;
   // private String username;
    private String email;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
    private List<BabyResponseDTO> babies;//اذي زدتها في خال اني اريدعرض جميع الاطفال الخاصين بالاب

}
