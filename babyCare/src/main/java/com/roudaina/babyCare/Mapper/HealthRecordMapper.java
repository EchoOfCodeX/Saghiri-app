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
    // دوال تحويل من رقم إلى Enum (لـ RequestDTO → Entity)
    // custom mapping for HeartRate
    default HeartRateStatus map(Integer value) {
        if(value == null) return null;
        if(value < 60) return HeartRateStatus.LOW;
        else if(value <= 100) return HeartRateStatus.NORMAL;
        else return HeartRateStatus.HIGH;
    }

    // custom mapping for Temperature
    default TemperatureStatus map(Double value) {
        if(value == null) return null;
        if(value < 36) return TemperatureStatus.LOW;
        else if(value <= 37.5) return TemperatureStatus.NORMAL;
        else return TemperatureStatus.HIGH;
    }

    // دوال تحويل من Enum إلى رقم (لـ Entity → ResponseDTO)
    // Enum -> Number mapping for ResponseDTO
    default Integer map(HeartRateStatus status) {
        if(status == null) return null;
        switch(status) {
            case LOW: return 55;      // example value for LOW
            case NORMAL: return 80;   // example value for NORMAL
            case HIGH: return 120;    // example value for HIGH
            default: return null;
        }
    }

    default Double map(TemperatureStatus status) {
        if(status == null) return null;
        switch(status) {
            case LOW: return 35.5;
            case NORMAL: return 37.0;
            case HIGH: return 38.5;
            default: return null;
        }
    }




    // RequestDTO -> Entity
    @Mapping(target = "id", ignore = true) // auto-generated
    @Mapping(target = "baby.id", source = "babyId") // نربط babyId من DTO بالـ relation
    @Mapping(target = "createdAt", ignore = true)
    @Mapping(target = "updatedAt", ignore = true)
    HealthRecord toEntity(HealthRecordRequestDTO dto);

    // Entity -> ResponseDTO
    @Mapping(target = "recordId", source = "id")
    @Mapping(target = "babyId", source = "baby.id")
    @Mapping(target = "babyName", source = "baby.name") // نرجع اسم البيبي في الـ response
    @Mapping(target = "temperatureStatus", source = "temperature") // يستخدم map(TemperatureStatus)
    @Mapping(target = "heartRateStatus", source = "heartRate") // يستخدم map(HeartRateStatus)
    HealthRecordResponseDTO toResponseDTO(HealthRecord entity);

    // Update Entity from UpdateDTO (ignore nulls)
    @Mapping(target = "createdAt", ignore = true)
    @Mapping(target = "updatedAt", ignore = true)
    @Mapping(target = "id", ignore = true)
    @Mapping(target = "baby", ignore = true)
    @BeanMapping(nullValuePropertyMappingStrategy = NullValuePropertyMappingStrategy.IGNORE)
    void updateHealthRecordFromDto(HealthRecordUpdateDTO dto, @MappingTarget HealthRecord entity);




}
