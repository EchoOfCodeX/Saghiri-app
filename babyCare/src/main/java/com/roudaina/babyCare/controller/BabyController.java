// BabyController.java
package com.roudaina.babyCare.controller;

import com.roudaina.babyCare.DTO.Baby.BabyRequestDTO;
import com.roudaina.babyCare.DTO.Baby.BabyResponseDTO;
import com.roudaina.babyCare.DTO.Baby.BabyUpdateDTO;
import com.roudaina.babyCare.Service.BabyService;
import org.springframework.web.multipart.MultipartFile;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.io.IOException;
import java.time.LocalDate;
import java.util.List;

@RestController                               // تعريف الكلاس كـ REST Controller
@RequestMapping("/api/babies")                // base URL لكل Baby endpoints
@RequiredArgsConstructor
public class BabyController {

    private final BabyService babyService;

    // 🟢 إنشاء Baby جديد
    @PostMapping
    public ResponseEntity<BabyResponseDTO> createBaby(@Valid @RequestBody BabyRequestDTO dto) {
        BabyResponseDTO created = babyService.createBaby(dto);
        return new ResponseEntity<>(created, HttpStatus.CREATED); // 201 Created
    }

    // 🟢 جلب جميع Babies
    @GetMapping
    public ResponseEntity<List<BabyResponseDTO>> getAllBabies() {
        List<BabyResponseDTO> babies = babyService.getAllBabies();
        return ResponseEntity.ok(babies);
    }

    // 🟢 جلب Baby واحد بالـ ID
    @GetMapping("/{id}")
    public ResponseEntity<BabyResponseDTO> getBabyById(@PathVariable Long id) {
        BabyResponseDTO baby = babyService.getBabyById(id);
        return ResponseEntity.ok(baby);
    }

    // 🟢 جلب Babies خاصين بـ Parent معيّن
    @GetMapping("/parent/{parentId}")
    public ResponseEntity<List<BabyResponseDTO>> getBabiesByParentId(@PathVariable Long parentId) {
        List<BabyResponseDTO> babies = babyService.getBabiesByParentId(parentId);
        return ResponseEntity.ok(babies);
    }

    // 🟢 البحث بالاسم داخل Babies ل Parent معيّن
    @GetMapping("/search")
    public ResponseEntity<List<BabyResponseDTO>> searchBabiesByParentAndName(
            @RequestParam Long parentId,
            @RequestParam String name) {
        List<BabyResponseDTO> babies = babyService.searchBabiesByParentAndName(parentId, name);
        return ResponseEntity.ok(babies);
    }

    // 🟢 جلب Babies حسب الفترة الزمنية (تاريخ الميلاد)
    @GetMapping("/birthdate-range")
    public ResponseEntity<List<BabyResponseDTO>> getBabiesByBirthDateRange(
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate startDate,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate endDate) {
        List<BabyResponseDTO> babies = babyService.getBabiesByBirthDateRange(startDate, endDate);
        return ResponseEntity.ok(babies);
    }

    // 🟢 جلب Babies عندهم حرارة عالية
    @GetMapping("/high-temperature")
    public ResponseEntity<List<BabyResponseDTO>> getBabiesWithHighTemperature(
            @RequestParam(defaultValue = "38.0") Double temperature) {
        List<BabyResponseDTO> babies = babyService.getBabiesWithHighTemperature(temperature);
        return ResponseEntity.ok(babies);
    }

    // 🟢 تعديل Baby
    @PutMapping("/{id}")
    public ResponseEntity<BabyResponseDTO> updateBaby(
            @PathVariable Long id,
            @Valid @RequestBody BabyUpdateDTO dto) {
        BabyResponseDTO updated = babyService.updateBaby(id, dto);
        return ResponseEntity.ok(updated);
    }

    // 🟢 حذف Baby
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteBaby(@PathVariable Long id) {
        babyService.deleteBaby(id);
        return ResponseEntity.noContent().build(); // 204 No Content
    }

    // 🟣 حفظ صورة البروفايل للطفل
    @PostMapping("/{id}/upload-profile-image")
    public ResponseEntity<String> uploadBabyProfileImage(
            @PathVariable Long id,
            @RequestParam("file") MultipartFile file) throws IOException {

        // نرسل الملف للسيرفس لحفظه
        String imageUrl = babyService.uploadBabyProfileImage(id, file);

        // نرجع رابط الصورة المحفوظة
        return ResponseEntity.ok(imageUrl);
    }


}
