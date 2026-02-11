package com.roudaina.babyCare.Mapper;
import com.roudaina.babyCare.DTO.VaccineSchedule.VaccineScheduleResponseDTO;
import com.roudaina.babyCare.DTO.VaccineSchedule.VaccineScheduleUpdateDTO;
import com.roudaina.babyCare.DTO.VaccineSchedule.VaccineScheduleRequestDTO;
import com.roudaina.babyCare.Enum.VaccineStatus;
import com.roudaina.babyCare.entity.VaccineSchedule;
import org.mapstruct.*;

import org.mapstruct.Mapping;

import java.time.LocalDate;

@Mapper(componentModel = "spring")
public interface VaccineScheduleMapper {
        // Default method لحساب الأيام المتأخرة
        default Integer calculateDaysOverdue(VaccineSchedule entity) {
                if(entity.getScheduledDate() == null) return null;
                LocalDate today = LocalDate.now();
                if(entity.getScheduledDate().isBefore(today)) {
                        return (int) java.time.temporal.ChronoUnit.DAYS.between(entity.getScheduledDate().toLocalDate(), today);
                }
                return 0;
        }


        // هنا نضع method الافتراضية للقيمة الافتراضية للـ Enum
        default VaccineStatus mapDefaultStatus() {
                return VaccineStatus.SCHEDULED;
        }




        // RequestDTO -> Entity
        @Mapping(target = "id", ignore = true)
      //  @Mapping(target = "baby.id", source = "babyId")
       // @Mapping(target = "vaccine.id", source = "vaccineId")
      //  @Mapping(source = "scheduledDate", target = "ScheduledDate")
        @Mapping(target = "createdAt", ignore = true)
        @Mapping(target = "updatedAt", ignore = true)
        @Mapping(target = "status", expression = "java(mapDefaultStatus())")// قيمة افتراضية عند الإنشاء
        @Mapping(target = "administeredDate", ignore = true)

        VaccineSchedule toEntity(VaccineScheduleRequestDTO dto);

        // Entity -> ResponseDTO
      //  @Mapping(target = "scheduleId", source = "id")
      //  @Mapping(target = "babyId", source = "baby.id")
     //   @Mapping(target = "babyName", source = "baby.name")
      //  @Mapping(target = "vaccineId", source = "vaccine.id")
       // @Mapping(target = "vaccineName", source = "vaccine.name")
        @Mapping(target = "recommendedAgeMonths",ignore = true)
        @Mapping(target = "totalVaccines",ignore = true)
        @Mapping(target = "completedVaccines",ignore = true)
        @Mapping(target = "pendingVaccines",ignore = true)
        @Mapping(target = "overdueVaccines",ignore = true)
        @Mapping(target = "daysOverdue", expression = "java(calculateDaysOverdue(entity))")
        VaccineScheduleResponseDTO toResponseDTO(VaccineSchedule entity);

        // UpdateDTO -> update Entity
        @Mapping(target = "id", ignore = true)
        @Mapping(target = "createdAt", ignore = true)
        @Mapping(target = "updatedAt", ignore = true)
        //@Mapping(target = "baby", ignore = true)
       // @Mapping(target = "vaccine", ignore = true)
        @Mapping(source = "status", target = "status")
        @Mapping(source = "administeredDate", target = "administeredDate")
        @Mapping(target = "scheduledDate", ignore = true)
        @Mapping(target = "babyId",ignore = true)
        @Mapping(target = "vaccineId",ignore = true)



        @BeanMapping(nullValuePropertyMappingStrategy = NullValuePropertyMappingStrategy.IGNORE)
        void updateEntityFromDto(VaccineScheduleUpdateDTO dto, @MappingTarget VaccineSchedule entity);

}
