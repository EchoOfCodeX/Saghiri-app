package com.roudaina.babyCare.Service;

import com.roudaina.babyCare.DTO.Baby.BabyRequestDTO;
import com.roudaina.babyCare.DTO.Baby.BabyResponseDTO;
import com.roudaina.babyCare.DTO.Baby.BabyUpdateDTO;
import com.roudaina.babyCare.Exception.ResourceNotFoundException;
import com.roudaina.babyCare.Mapper.BabyMapper;
import com.roudaina.babyCare.Repository.*;
import com.roudaina.babyCare.entity.Baby;
import com.roudaina.babyCare.entity.Parent;
import com.roudaina.babyCare.entity.VaccineSchedule;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class BabyService{
    private final BabyRepository babyRepository;
    private final ParentRepository parentRepository;
    private final BabyMapper babyMapper;

    /**
     * Create a new baby
     */
    public BabyResponseDTO createBaby(BabyRequestDTO requestDto) {
        // Validate that parent exists
        if (!parentRepository.existsById(requestDto.getParentId())) {
            throw new ResourceNotFoundException("Parent not found with id: " + requestDto.getParentId());
        }

        // Convert DTO to Entity
        Baby baby = babyMapper.toEntity(requestDto);

        // Save to database
        Baby savedBaby = babyRepository.save(baby);

        // Convert to Response DTO and return
        return babyMapper.toResponseDTO(savedBaby);
    }

    /**
     * Get baby by ID
     */
    @Transactional(readOnly = true)
    public BabyResponseDTO getBabyById(Long id) {
        Baby baby = babyRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Baby not found with id: " + id));

        return babyMapper.toResponseDTO(baby);
    }

    /**
     * Get all babies
     */
    @Transactional(readOnly = true)
    public List<BabyResponseDTO> getAllBabies() {
        return babyRepository.findAll()
                .stream()
                .map(babyMapper::toResponseDTO)
                .collect(Collectors.toList());
    }

    /**
     * Get all babies for a specific parent
     */
    @Transactional(readOnly = true)
    public List<BabyResponseDTO> getBabiesByParentId(Long parentId) {
        // Validate that parent exists
        if (!parentRepository.existsById(parentId)) {
            throw new ResourceNotFoundException("Parent not found with id: " + parentId);
        }

        return babyRepository.findByParentId(parentId)
                .stream()
                .map(babyMapper::toResponseDTO)
                .collect(Collectors.toList());
    }

    /**
     * Update baby
     */
    public BabyResponseDTO updateBaby(Long id, BabyUpdateDTO updateDto) {
        // Find existing baby
        Baby baby = babyRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Baby not found with id: " + id));

        // Update entity from DTO
        babyMapper.updateEntity(updateDto, baby);

        // Save and return
        Baby updatedBaby = babyRepository.save(baby);
        return babyMapper.toResponseDTO(updatedBaby);
    }

    /**
     * Delete baby
     */
    public void deleteBaby(Long id) {
        // Check if baby exists
        if (!babyRepository.existsById(id)) {
            throw new ResourceNotFoundException("Baby not found with id: " + id);
        }

        babyRepository.deleteById(id);
    }

    /**
     * Check if baby exists
     */
    @Transactional(readOnly = true)
    public boolean existsById(Long id) {
        return babyRepository.existsById(id);
    }

    /**
     * Get baby count for a parent
     */
    @Transactional(readOnly = true)
    public long countBabiesByParentId(Long parentId) {
        return babyRepository.countByParentId(parentId);
    }
}
