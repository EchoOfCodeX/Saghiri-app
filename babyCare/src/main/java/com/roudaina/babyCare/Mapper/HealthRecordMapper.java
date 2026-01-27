package com.roudaina.babyCare.Mapper;
import com.roudaina.babyCare.DTO.HealthRecord.HealthRecordRequestDTO;


import com.roudaina.babyCare.DTO.HealthRecord.HealthRecordResponseDTO;
import com.roudaina.babyCare.DTO.HealthRecord.HealthRecordUpdateDTO;
import com.roudaina.babyCare.entity.HealthRecord;
import org.mapstruct.Mapper;
import org.mapstruct.*;

@Mapper(componentModel = "spring")
public interface HealthRecordMapper {

    // RequestDTO -> Entity
    @Mapping(target = "id", ignore = true) // auto-generated
    @Mapping(target = "baby.id", source = "babyId") // نربط babyId من DTO بالـ relation
    HealthRecord toEntity(HealthRecordRequestDTO dto);

    // Entity -> ResponseDTO
    @Mapping(target = "recordId", source = "id")
    @Mapping(target = "babyId", source = "baby.id")
    @Mapping(target = "babyName", source = "baby.name") // نرجع اسم البيبي في الـ response
    HealthRecordResponseDTO toResponseDTO(HealthRecord entity);

    // Update Entity from UpdateDTO (ignore nulls)
    @BeanMapping(nullValuePropertyMappingStrategy = NullValuePropertyMappingStrategy.IGNORE)
    void updateHealthRecordFromDto(HealthRecordUpdateDTO dto, @MappingTarget HealthRecord entity);




}
