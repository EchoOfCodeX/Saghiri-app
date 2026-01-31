package com.roudaina.babyCare.Mapper;
import com.roudaina.babyCare.DTO.Vaccine.VaccineRequestDTO;
import com.roudaina.babyCare.DTO.Vaccine.VaccineResponseDTO;
import com.roudaina.babyCare.DTO.Vaccine.VaccineUpdateDTO;
import com.roudaina.babyCare.entity.Vaccine;
import org.mapstruct.*;

@Mapper(componentModel = "spring", uses = {VaccineScheduleMapper.class})
public interface VaccineMapper {

        // Convert VaccineRequestDTO -> Vaccine Entity
        @Mapping(target = "id", ignore = true)  // auto-generated
        @Mapping(target = "name",source = "vaccineName")
        @Mapping(target = "createdAt", ignore = true)
        @Mapping(target = "updatedAt", ignore = true)
        @Mapping(target = "vaccineSchedules", ignore = true) // نتركها فارغة عند الإنشاء
        Vaccine toEntity(VaccineRequestDTO dto);

        // Convert Vaccine Entity -> VaccineResponseDTO
        @Mapping(target = "vaccineId", source = "id")
        @Mapping(target = "vaccineName",source = "name")
        @Mapping(target = "vaccineSchedules", source = "vaccineSchedules")// سيستخدم VaccineScheduleMapper
        VaccineResponseDTO toResponseDTO(Vaccine entity);

        // Update Vaccine from VaccineUpdateDTO (only non-null values)
        @Mapping(target = "id", ignore = true)
        @Mapping(target = "createdAt", ignore = true)
        @Mapping(target = "updatedAt", ignore = true)
        @Mapping(target = "vaccineSchedules", ignore = true)
        @Mapping(source = "vaccineName", target = "name")
        @Mapping(source = "description", target = "description")
        @Mapping(source = "requiredDoses", target = "requiredDoses")
        @BeanMapping(nullValuePropertyMappingStrategy = NullValuePropertyMappingStrategy.IGNORE)
        void updateVaccineFromDto(VaccineUpdateDTO dto, @MappingTarget Vaccine entity);

}
