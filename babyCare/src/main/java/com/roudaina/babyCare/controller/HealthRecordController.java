// HealthRecordController.java
package com.roudaina.babyCare.controller;


import com.roudaina.babyCare.Service.HealthRecordService;
import com.roudaina.babyCare.DTO.HealthRecord.HealthRecordRequestDTO;
import com.roudaina.babyCare.DTO.HealthRecord.HealthRecordResponseDTO;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.List;

@RestController                                    // تعريف الكلاس كـ REST Controller
@RequestMapping("/api/health-records")             // base URL لكل HealthRecord endpoints
@RequiredArgsConstructor
public class HealthRecordController {

    private final HealthRecordService healthRecordService;

    //  إنشاء HealthRecord جديد
    @PostMapping
    public ResponseEntity<HealthRecordResponseDTO> createHealthRecord(
            @Valid @RequestBody HealthRecordRequestDTO dto ){
        HealthRecordResponseDTO created = healthRecordService.createHealthRecord(dto);
        return new ResponseEntity<>(created, HttpStatus.CREATED); // 201 Created
    }

    //  جلب جميع HealthRecords
    @GetMapping
    public ResponseEntity<List<HealthRecordResponseDTO>> getAllHealthRecords() {
        List<HealthRecordResponseDTO> records = healthRecordService.getAllHealthRecords();
        return ResponseEntity.ok(records);
    }

    //  جلب HealthRecord واحد بالـ ID
    @GetMapping("/{id}")
    public ResponseEntity<HealthRecordResponseDTO> getHealthRecordById(@PathVariable Long id) {
        HealthRecordResponseDTO record = healthRecordService.getHealthRecordById(id);
        return ResponseEntity.ok(record);
    }

    // جلب HealthRecords خاصين بـ Baby معيّن
    @GetMapping("/baby/{babyId}")
    public ResponseEntity<List<HealthRecordResponseDTO>> getRecordsByBabyId(@PathVariable Long babyId) {
        List<HealthRecordResponseDTO> records = healthRecordService.getRecordsByBabyId(babyId);
        return ResponseEntity.ok(records);
    }

    // البحث حسب الفترة الزمنية (تاريخ القياس)
    @GetMapping("/date-range")
    public ResponseEntity<List<HealthRecordResponseDTO>> getRecordsByDateRange(
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate startDate,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate endDate) {
        List<HealthRecordResponseDTO> records = healthRecordService.getRecordsByDateRange(startDate, endDate);
        return ResponseEntity.ok(records);
    }

    //  تعديل HealthRecord
    @PutMapping("/{id}")
    public ResponseEntity<HealthRecordResponseDTO> updateHealthRecord(
            @PathVariable Long id,
            @Valid @RequestBody HealthRecordRequestDTO dto) {
        HealthRecordResponseDTO updated = healthRecordService.updateHealthRecord(id, dto);
        return ResponseEntity.ok(updated);
    }

    //  حذف HealthRecord
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteHealthRecord(@PathVariable Long id) {
        healthRecordService.deleteHealthRecord(id);
        return ResponseEntity.noContent().build(); // 204 No Content
    }
}
