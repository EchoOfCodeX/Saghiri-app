package com.roudaina.babyCare.controller;

import com.roudaina.babyCare.DTO.Baby.BabyRequestDTO;
import com.roudaina.babyCare.DTO.Baby.BabyResponseDTO;
import com.roudaina.babyCare.DTO.Baby.BabyUpdateDTO;
import com.roudaina.babyCare.DTO.Common.ApiResponse;
import com.roudaina.babyCare.Service.*;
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
    //  إنشاء Baby جديد
    @PostMapping
    public ResponseEntity<ApiResponse<BabyResponseDTO>>createBaby(@Valid @RequestBody BabyRequestDTO dto) {
        BabyResponseDTO created =babyService.createBaby(dto);
        ApiResponse<BabyResponseDTO> response = ApiResponse.success(created, "Baby created successfully");
        return new ResponseEntity<>(created, HttpStatus.CREATED); // 201 Created
    }

    // جلب جميع Babies
    @GetMapping
    public ResponseEntity<ApiResponse<List<BabyResponseDTO>>>getAllBabies() {
        List<BabyResponseDTO> babies = babyService.getAllBabies();
        ApiResponse<List<BabyResponseDTO>> response = ApiResponse.success(babies, "List of all babies");
        return ResponseEntity.ok(babies);
    }

    // جلب Baby واحد بالـ ID
    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<BabyResponseDTO>>getBabyById(@PathVariable Long id) {
        BabyResponseDTO baby = babyService.getBabyById(id);
        ApiResponse<BabyResponseDTO> response = ApiResponse.success(baby, "Baby data retrieved successfully");
        return ResponseEntity.ok(baby);
    }

    // جلب Babies خاصين بـ Parent معيّن
    @GetMapping("/parent/{parentId}")
    public ResponseEntity<ApiResponse<List<BabyResponseDTO>>>getBabiesByParentId(@PathVariable Long parentId) {
        List<BabyResponseDTO> babies = babyService.getBabiesByParentId(parentId);
        ApiResponse<List<BabyResponseDTO>> response = ApiResponse.success(babies, "Babies of parent retrieved successfully");
        return ResponseEntity.ok(babies);
    }

    // البحث بالاسم داخل Babies ل Parent معيّن
    @GetMapping("/search")
    public ResponseEntity<ApiResponse<List<BabyResponseDTO>>>searchBabiesByParentAndName(
            @RequestParam Long parentId,
            @RequestParam String name) {
        List<BabyResponseDTO> babies = babyService.searchBabiesByParentAndName(parentId, name);
        ApiResponse<List<BabyResponseDTO>> response = ApiResponse.success(babies, "Search results retrieved successfully");
        return ResponseEntity.ok(babies);
    }

    //  جلب Babies حسب الفترة الزمنية (تاريخ الميلاد)
    @GetMapping("/birthdate-range")
    public ResponseEntity<ApiResponse<List<BabyResponseDTO>>>getBabiesByBirthDateRange(
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate startDate,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate endDate) {
        List<BabyResponseDTO> babies = babyService.getBabiesByBirthDateRange(startDate, endDate);
        ApiResponse<List<BabyResponseDTO>> response = ApiResponse.success(babies, "Babies in the given birthdate range retrieved successfully");
        return ResponseEntity.ok(babies);
    }

    // جلب Babies عندهم حرارة عالية
    @GetMapping("/high-temperature")
    public ResponseEntity<ApiResponse<List<BabyResponseDTO>>>getBabiesWithHighTemperature(
            @RequestParam(defaultValue = "38.0") Double temperature) {
        List<BabyResponseDTO> babies = babyService.getBabiesWithHighTemperature(temperature);
        ApiResponse<List<BabyResponseDTO>> response = ApiResponse.success(babies, "Babies with high temperature retrieved successfully");
        return ResponseEntity.ok(babies);
    }

    // تعديل Baby
    @PutMapping("/{id}")
    public ResponseEntity<ApiResponse<BabyResponseDTO>>updateBaby(
            @PathVariable Long id,
            @Valid @RequestBody BabyUpdateDTO dto) {
        BabyResponseDTO updated = babyService.updateBaby(id, dto);
        ApiResponse<BabyResponseDTO> response = ApiResponse.success(updated, "Baby updated successfully");
        return ResponseEntity.ok(updated);
    }

    // حذف Baby
    @DeleteMapping("/{id}")
    public ResponseEntity<ApiResponse<Void>>deleteBaby(@PathVariable Long id) {
        babyService.deleteBaby(id);
        ApiResponse<Void> response = ApiResponse.success(null, "Baby deleted successfully");
        return ResponseEntity.noContent().build(); // 204 No Content
    }



}
