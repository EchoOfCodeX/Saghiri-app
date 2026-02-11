// MedicalReminderController.java
package com.roudaina.babyCare.controller;

import com.roudaina.babyCare.Service.MedicalReminderService;
import com.roudaina.babyCare.DTO.MedicalReminder.MedicalReminderRequestDTO;
import com.roudaina.babyCare.DTO.MedicalReminder.MedicalReminderResponseDTO;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController                                           // تعريف الكلاس كـ REST Controller
@RequestMapping("/api/medical-reminders")                // base URL لكل API خاصة بالتذكيرات الطبية
@RequiredArgsConstructor
public class MedicalReminderController {

    private final MedicalReminderService medicalReminderService;

    // 🟢 إنشاء تذكير طبي جديد
    @PostMapping
    public ResponseEntity<MedicalReminderResponseDTO> createReminder(
            @Valid @RequestBody MedicalReminderRequestDTO dto) {
        MedicalReminderResponseDTO created = medicalReminderService.createReminder(dto);
        return new ResponseEntity<>(created, HttpStatus.CREATED); // 201 Created
    }

    //  جلب كل التذكيرات الطبية
    @GetMapping
    public ResponseEntity<List<MedicalReminderResponseDTO>> getAllReminders() {
        List<MedicalReminderResponseDTO> reminders = medicalReminderService.getAllReminders();
        return ResponseEntity.ok(reminders);
    }

    //  جلب تذكير طبي واحد بالـ ID
    @GetMapping("/{id}")
    public ResponseEntity<MedicalReminderResponseDTO> getReminderById(@PathVariable Long id) {
        MedicalReminderResponseDTO reminder = medicalReminderService.getReminderById(id);
        return ResponseEntity.ok(reminder);
    }

    // جلب التذكيرات الطبية الخاصة بطفل معيّن
    @GetMapping("/baby/{babyId}")
    public ResponseEntity<List<MedicalReminderResponseDTO>> getRemindersByBabyId(@PathVariable Long babyId) {
        List<MedicalReminderResponseDTO> reminders = medicalReminderService.getRemindersByBabyId(babyId);
        return ResponseEntity.ok(reminders);
    }

    //  تحديث تذكير طبي
    @PutMapping("/{id}")
    public ResponseEntity<MedicalReminderResponseDTO> updateReminder(
            @PathVariable Long id,
            @Valid @RequestBody MedicalReminderRequestDTO dto) {
        MedicalReminderResponseDTO updated = medicalReminderService.updateReminder(id, dto);
        return ResponseEntity.ok(updated);
    }

    //  حذف تذكير طبي
    
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteReminder(@PathVariable Long id) {
        medicalReminderService.deleteReminder(id);
        return ResponseEntity.noContent().build(); // 204 No Content
    }
}
