// VaccineController.java
package com.roudaina.babyCare.controller;

import com.roudaina.babyCare.Service.VaccineService;
import com.roudaina.babyCare.DTO.Vaccine.VaccineRequestDTO;
import com.roudaina.babyCare.DTO.Vaccine.VaccineResponseDTO;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController                                   // تعريف الكلاس كـ REST Controller
@RequestMapping("/api/vaccines")                  // base URL لكل Vaccine endpoints
@RequiredArgsConstructor
public class VaccineController {

    private final VaccineService vaccineService;

    //  إنشاء لقاح جديد
    @PostMapping
    public ResponseEntity<VaccineResponseDTO> createVaccine(
            @Valid @RequestBody VaccineRequestDTO dto) {
        VaccineResponseDTO created = vaccineService.createVaccine(dto);
        return new ResponseEntity<>(created, HttpStatus.CREATED); // 201 Created
    }

    //  جلب جميع اللقاحات
    @GetMapping
    public ResponseEntity<List<VaccineResponseDTO>> getAllVaccines() {
        List<VaccineResponseDTO> vaccines = vaccineService.getAllVaccines();
        return ResponseEntity.ok(vaccines);
    }

    //  جلب لقاح واحد بالـ ID
    @GetMapping("/{id}")
    public ResponseEntity<VaccineResponseDTO> getVaccineById(@PathVariable Long id) {
        VaccineResponseDTO vaccine = vaccineService.getVaccineById(id);
        return ResponseEntity.ok(vaccine);
    }

    //  البحث عن لقاح بالاسم
    @GetMapping("/search")
    public ResponseEntity<List<VaccineResponseDTO>> searchVaccinesByName(@RequestParam String name) {
        List<VaccineResponseDTO> vaccines = vaccineService.searchVaccinesByName(name);
        return ResponseEntity.ok(vaccines);
    }

    //  تعديل لقاح
    @PutMapping("/{id}")
    public ResponseEntity<VaccineResponseDTO> updateVaccine(
            @PathVariable Long id,
            @Valid @RequestBody VaccineRequestDTO dto) {
        VaccineResponseDTO updated = vaccineService.updateVaccine(id, dto);
        return ResponseEntity.ok(updated);
    }

    //  حذف لقاح
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteVaccine(@PathVariable Long id) {
        vaccineService.deleteVaccine(id);
        return ResponseEntity.noContent().build(); // 204 No Content
    }
}
