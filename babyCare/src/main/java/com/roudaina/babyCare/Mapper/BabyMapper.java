package com.roudaina.babyCare.Mapper;

import com.roudaina.babyCare.DTO.Baby.BabyRequestDTO;
import com.roudaina.babyCare.DTO.Baby.BabyResponseDTO;
import com.roudaina.babyCare.DTO.Baby.BabyUpdateDTO;
import com.roudaina.babyCare.entity.Baby;
import org.mapstruct.*;


@Mapper(
        componentModel = "spring",
        uses = {
                HealthRecordMapper.class,
                VaccineScheduleMapper.class,
                MedicalReminderMapper.class
        }
)
public interface BabyMapper {


    // Convert BabyRequestDTO -> Baby Entity
    @Mapping(target = "id", ignore = true) // ID is auto-generated
   // @Mapping(target = "parent.id", source = "parentId")
    // map parentId to parent relation
    @Mapping(target = "createdAt", ignore = true)
    @Mapping(target = "updatedAt", ignore = true)
    //@Mapping(target = "healthRecords", ignore = true)
    //@Mapping(target = "vaccineSchedules", ignore = true)
   // @Mapping(target = "medicalReminders", ignore = true)

    Baby toEntity(BabyRequestDTO dto);




    // Convert Baby Entity -> BabyResponseDTO
  //  @Mapping(target = "healthRecords", source = "healthRecords")
    //@Mapping(target = "vaccineSchedules", source = "vaccineSchedules")
    //@Mapping(target = "medicalReminders", source = "medicalReminders")

    //@Mapping(target = "babyId", source = "id")
    //@Mapping(target = "parentId", source = "parent.id")
    //@Mapping(target = "parentName", source = "parent.name")
    //@Mapping(target = "email", source = "parent.email")
    @Mapping(target = "ageInMonths", ignore = true)
    @Mapping(target = "ageInDays", ignore = true)
    @Mapping(target = "ageDescription", ignore = true)
    @Mapping(target = "latestTemperature", ignore = true)
    @Mapping(target = "latestHeartRate", ignore = true)
    @Mapping(target = "lastRecordedAt", ignore = true)
    @Mapping(target = "totalHealthRecords", ignore = true)
    @Mapping(target = "lastCheckupDate", ignore = true)
    @Mapping(target = "totalVaccines", ignore = true)
    @Mapping(target = "completedVaccines", ignore = true)
    @Mapping(target = "overdueVaccines", ignore = true)
    @Mapping(target = "activeReminders", ignore = true)
    BabyResponseDTO toResponseDTO(Baby entity);

    // Update Baby from BabyUpdateDTO  to entity baby

    @Mapping(target = "id", ignore = true)
    @Mapping(target = "parentId", ignore = true)
    @Mapping(target = "createdAt", ignore = true)
    @Mapping(target = "updatedAt", ignore = true)
   // @Mapping(target = "healthRecords", ignore = true)
    //@Mapping(target = "vaccineSchedules", ignore = true)
    //@Mapping(target = "medicalReminders", ignore = true)
   // @Mapping(target = "name", source = "babyName")
   // @BeanMapping(nullValuePropertyMappingStrategy = NullValuePropertyMappingStrategy.IGNORE)
    void updateEntity (BabyUpdateDTO dto, @MappingTarget Baby baby);
}








