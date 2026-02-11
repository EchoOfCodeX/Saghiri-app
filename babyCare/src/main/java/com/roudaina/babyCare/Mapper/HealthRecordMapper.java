package com.roudaina.babyCare.Mapper;
import com.roudaina.babyCare.DTO.HealthRecord.HealthRecordRequestDTO;


import com.roudaina.babyCare.DTO.HealthRecord.HealthRecordResponseDTO;
import com.roudaina.babyCare.DTO.HealthRecord.HealthRecordUpdateDTO;
import com.roudaina.babyCare.Enum.HeartRateStatus;
import com.roudaina.babyCare.Enum.TemperatureStatus;
import com.roudaina.babyCare.entity.HealthRecord;
import org.mapstruct.Mapper;
import org.mapstruct.*;

@Mapper(componentModel = "spring")
public interface HealthRecordMapper {

    // RequestDTO -> Entity
    @Mapping(target = "id", ignore = true) // auto-generated
   // @Mapping(target = "baby.id", source = "babyId") // نربط babyId من DTO بالـ relation
    @Mapping(target = "createdAt", ignore = true)
    @Mapping(target = "healthAlert",ignore = true)
    @Mapping(target = "temperatureStatus", ignore = true)
    @Mapping(target = "heartRateStatus", ignore = true)

    HealthRecord toEntity(HealthRecordRequestDTO dto);

    // Entity -> ResponseDTO
   // @Mapping(target = "recordId", source = "id")
   // @Mapping(target = "babyId", source = "baby.id")
    //@Mapping(target = "babyName", source = "baby.name") // نرجع اسم البيبي في الـ response
   // @Mapping(target = "temperatureStatus", expression = "java(calculateTemperatureStatus(entity.getTemperature()))")
    //@Mapping(target = "heartRateStatus", expression = "java(calculateHeartRateStatus(entity.getHeartRate()))")
    HealthRecordResponseDTO toResponseDTO(HealthRecord entity);

    // Update Entity from UpdateDTO (ignore nulls)
    @Mapping(target = "createdAt", ignore = true)
    //@Mapping(target = "updatedAt", ignore = true)
    @Mapping(target = "id", ignore = true)
    @Mapping(target = "healthAlert",ignore = true)
    @Mapping(target = "babyId",ignore = true)
    @Mapping(target = "temperatureStatus", ignore = true)
    @Mapping(target = "heartRateStatus", ignore = true)
   // @Mapping(target = "baby", ignore = true)
    @BeanMapping(nullValuePropertyMappingStrategy = NullValuePropertyMappingStrategy.IGNORE)
    void updateHealthRecordFromDto(HealthRecordUpdateDTO dto, @MappingTarget HealthRecord entity);




}
