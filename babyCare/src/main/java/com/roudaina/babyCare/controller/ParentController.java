// ParentController.java
package com.roudaina.babyCare.controller;

import com.roudaina.babyCare.DTO.Parent.ParentUpdateDTO;
import com.roudaina.babyCare.DTO.Parent.ParentResponseDTO;
import com.roudaina.babyCare.DTO.Parent.ParentRequestDTO;
import com.roudaina.babyCare.DTO.Parent.ParentPasswordUpdateDTO;
import com.roudaina.babyCare.Service.ParentService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController                           // REST Controller
@RequestMapping("/api/parents")           // base path لكل الـ endpoints
@RequiredArgsConstructor
public class ParentController {

    private final ParentService parentService;

    // 🟢 إنشاء Parent جديد
    @PostMapping
    public ResponseEntity<ParentResponseDTO> createParent(@Valid @RequestBody ParentRequestDTO dto) {
        ParentResponseDTO created = parentService.createParent(dto);
        return new ResponseEntity<>(created, HttpStatus.CREATED); // 201 Created
    }

    // 🟢 جلب جميع الـ Parents
    @GetMapping
    public ResponseEntity<List<ParentResponseDTO>> getAllParents() {
        List<ParentResponseDTO> parents = parentService.getAllParents();
        return ResponseEntity.ok(parents);
    }

    // 🟢 جلب Parent حسب الـ ID
    @GetMapping("/{id}")
    public ResponseEntity<ParentResponseDTO> getParentById(@PathVariable Long id) {
        ParentResponseDTO parent = parentService.getParentById(id);
        return ResponseEntity.ok(parent);
    }

    // 🟢 جلب Parent مع الأطفال المرتبطين به
    @GetMapping("/{id}/with-babies")
    public ResponseEntity<ParentResponseDTO> getParentWithBabies(@PathVariable Long id) {
        ParentResponseDTO parent = parentService.getParentWithBabies(id);
        return ResponseEntity.ok(parent);
    }

    // 🟢 جلب Parent حسب الـ Email
    @GetMapping("/email/{email}")
    public ResponseEntity<ParentResponseDTO> getParentByEmail(@PathVariable String email) {
        ParentResponseDTO parent = parentService.getParentByEmail(email);
        return ResponseEntity.ok(parent);
    }

    // 🟢 البحث عن Parents بالاسم
    @GetMapping("/search")
    public ResponseEntity<List<ParentResponseDTO>> searchParentsByName(@RequestParam String name) {
        List<ParentResponseDTO> parents = parentService.searchParentsByName(name);
        return ResponseEntity.ok(parents);
    }

    // 🟢 تحديث بيانات Parent
    @PutMapping("/{id}")
    public ResponseEntity<ParentResponseDTO> updateParent(
            @PathVariable Long id,
            @Valid @RequestBody ParentUpdateDTO dto) {
        ParentResponseDTO updated = parentService.updateParent(id, dto);
        return ResponseEntity.ok(updated);
    }

    // 🟢 تحديث كلمة السر
    @PutMapping("/{id}/password")
    public ResponseEntity<Void> updatePassword(
            @PathVariable Long id,
            @Valid @RequestBody ParentPasswordUpdateDTO dto) {
        parentService.updatePassword(id, dto);
        return ResponseEntity.noContent().build(); // 204 No Content
    }

    // 🟢 حذف Parent
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteParent(@PathVariable Long id) {
        parentService.deleteParent(id);
        return ResponseEntity.noContent().build();
    }
}
