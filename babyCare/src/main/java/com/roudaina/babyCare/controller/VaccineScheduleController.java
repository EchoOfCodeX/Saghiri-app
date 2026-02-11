// VaccineScheduleController.java
package com.roudaina.babyCare.controller;

import com.roudaina.babyCare.Service.VaccineScheduleService;
import com.roudaina.babyCare.DTO.VaccineSchedule.VaccineScheduleRequestDTO;
import com.roudaina.babyCare.DTO.VaccineSchedule.VaccineScheduleResponseDTO;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController                                      // تعريف الكلاس كـ REST Controller
@RequestMapping("/api/vaccine-schedules")            // base URL لكل VaccineSchedule endpoints
@RequiredArgsConstructor
public class VaccineScheduleController {

    private final VaccineScheduleService vaccineScheduleService;

    //  إنشاء جدول لقاح جديد
    @PostMapping
    public ResponseEntity<VaccineScheduleResponseDTO> createSchedule(
            @Valid @RequestBody VaccineScheduleRequestDTO dto) {
        VaccineScheduleResponseDTO created = vaccineScheduleService.createSchedule(dto);
        return new ResponseEntity<>(created, HttpStatus.CREATED); // 201 Created
    }

    // جلب كل جداول اللقاحات
    @GetMapping
    public ResponseEntity<List<VaccineScheduleResponseDTO>> getAllSchedules() {
        List<VaccineScheduleResponseDTO> schedules = vaccineScheduleService.getAllSchedules();
        return ResponseEntity.ok(schedules);
    }

    //  جلب جدول واحد بالـ ID
    @GetMapping("/{id}")
    public ResponseEntity<VaccineScheduleResponseDTO> getScheduleById(@PathVariable Long id) {
        VaccineScheduleResponseDTO schedule = vaccineScheduleService.getScheduleById(id);
        return ResponseEntity.ok(schedule);
    }

    //  جلب جداول اللقاحات حسب الطفل
    @GetMapping("/baby/{babyId}")
    public ResponseEntity<List<VaccineScheduleResponseDTO>> getSchedulesByBabyId(@PathVariable Long babyId) {
        List<VaccineScheduleResponseDTO> schedules = vaccineScheduleService.getSchedulesByBabyId(babyId);
        return ResponseEntity.ok(schedules);
    }

    //  جلب جداول اللقاحات حسب اللقاح
    @GetMapping("/vaccine/{vaccineId}")
    public ResponseEntity<List<VaccineScheduleResponseDTO>> getSchedulesByVaccineId(@PathVariable Long vaccineId) {
        List<VaccineScheduleResponseDTO> schedules = vaccineScheduleService.getSchedulesByVaccineId(vaccineId);
        return ResponseEntity.ok(schedules);
    }

    //  تحديث جدول لقاح
    @PutMapping("/{id}")
    public ResponseEntity<VaccineScheduleResponseDTO> updateSchedule(
            @PathVariable Long id,
            @Valid @RequestBody VaccineScheduleRequestDTO dto) {
        VaccineScheduleResponseDTO updated = vaccineScheduleService.updateSchedule(id, dto);
        return ResponseEntity.ok(updated);
    }

    //  حذف جدول لقاح
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteSchedule(@PathVariable Long id) {
        vaccineScheduleService.deleteSchedule(id);
        return ResponseEntity.noContent().build(); // 204 No Content
    }
}
