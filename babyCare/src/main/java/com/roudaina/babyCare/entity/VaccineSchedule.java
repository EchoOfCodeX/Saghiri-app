package com.roudaina.babyCare.entity;

import com.roudaina.babyCare.Enum.VaccineStatus;
import jakarta.persistence.*;
import jakarta.validation.constraints.Future;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.*;


import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Getter
@Setter
@Table(name = "vaccine_schedules")
@NoArgsConstructor
@AllArgsConstructor
@Builder
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
public class VaccineSchedule {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
     @Column(name = "schedule_id")
    @EqualsAndHashCode.Include
    private Long id;

    @NotNull(message = "Appointment date is required")
    @Future(message = "Appointment date must be in the future")
    @Column(name = "scheduled_date", nullable = false)
    private LocalDate scheduledDate;

@NotNull(message = "Status is required")
@Enumerated(EnumType.STRING)
@Column(name = "status", nullable = false)
@Builder.Default
private VaccineStatus status = VaccineStatus.SCHEDULED;

    @Column(name = "administered_date")
    private LocalDate administeredDate;

    @Size(max = 1000, message = "Notes must be less than 1000 characters")
    @Column(name = "notes", columnDefinition = "TEXT")
    private String notes;


    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;


    @Column(name = "updated_at")
    private LocalDateTime updatedAt;


    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
        updatedAt = LocalDateTime.now();
    }

    @PreUpdate
    protected void onUpdate() {
        updatedAt = LocalDateTime.now();
    }


    //relationship jpa
    @NotNull(message = "Baby ID is required")
    @Column(name = "baby_id", nullable = false)
    private Long babyId;

    @NotNull(message = "Vaccine ID is required")
    @Column(name = "vaccine_id", nullable = false)
    private Long vaccineId;
}
