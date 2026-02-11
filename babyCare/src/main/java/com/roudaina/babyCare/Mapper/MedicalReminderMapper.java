package com.roudaina.babyCare.Mapper;
import com.roudaina.babyCare.DTO.MedicalReminder.MedicalReminderResponseDTO;
import com.roudaina.babyCare.DTO.MedicalReminder.MedicalReminderUpdateDTO;
import com.roudaina.babyCare.DTO.MedicalReminder.MedicalReminderRequestDTO;
import com.roudaina.babyCare.entity.MedicalReminder;
import org.mapstruct.*;


import org.mapstruct.Mapper;


@Mapper(componentModel = "spring")
public interface MedicalReminderMapper {

        // RequestDTO -> Entity
        @Mapping(target = "id", ignore = true) // id auto-generated
      //  @Mapping(target = "baby.id", source = "babyId") // ربط العلاقة مع Baby
        @Mapping(target = "status", ignore = true)
        @Mapping(target = "createdAt", ignore = true)
        @Mapping(target = "updatedAt", ignore = true)
        MedicalReminder toEntity(MedicalReminderRequestDTO dto);

        // Entity -> ResponseDTO
       // @Mapping(target = "reminderId", source = "id")
        //@Mapping(target = "babyId", source = "baby.id")
        //@Mapping(target = "babyName", source = "baby.name")
        MedicalReminderResponseDTO toResponseDTO(MedicalReminder entity);

        // Update existing MedicalReminder (ignore null values)
        @Mapping(target = "id", ignore = true)
      //  @Mapping(target = "baby", ignore = true)
        @Mapping(target = "reminderType", ignore = true)
        @Mapping(target = "createdAt", ignore = true)
        @Mapping(target = "updatedAt", ignore = true)
        @Mapping(target ="babyId",ignore = true)
        @BeanMapping(nullValuePropertyMappingStrategy = NullValuePropertyMappingStrategy.IGNORE)
        void updateMedicalReminderFromDto(MedicalReminderUpdateDTO dto, @MappingTarget MedicalReminder entity);

}
