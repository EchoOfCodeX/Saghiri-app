package com.roudaina.babyCare.entity;

import com.roudaina.babyCare.Enum.RecurrencePattern;
import com.roudaina.babyCare.Enum.ReminderStatus;
import com.roudaina.babyCare.Enum.ReminderType;
import jakarta.persistence.*;
import jakarta.validation.constraints.Future;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.time.LocalDateTime;

@Entity
@Table(name = "medical_reminders")
@Getter
@Setter
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class MedicalReminder {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name="reminder_id")
    @EqualsAndHashCode.Include
    private Long id;


    @NotNull(message = "Reminder type is required")
    @Enumerated(EnumType.STRING)
    @Column(name = "reminder_type", nullable = false)
    private ReminderType reminderType;


    @NotBlank(message = "Reminder title is required")
    @Size(max = 200, message = "Title must be less than 200 characters")
    @Column(name = "title", nullable = false, length = 200)
    private String title;


    @NotNull(message = "Reminder date is required")
    @Future(message = "Reminder date must be in the future")
    @Column(name = "reminder_date", nullable = false)
    private LocalDateTime reminderDate;


    @NotNull(message = "Reminder status is required")
    @Enumerated(EnumType.STRING)
    @Column(name = "status", nullable = false)
    private ReminderStatus status;


    private String description;



    @Builder.Default
    @Column(name = "is_recurring")
    private Boolean isRecurring = false;


    @Enumerated(EnumType.STRING)
    @Column(name = "recurrence_pattern")
    private RecurrencePattern recurrencePattern;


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


    //realtionship jpa
    @NotNull(message = "Baby ID is required")
    @Column(name = "baby_id", nullable = false)
    private Long babyId;



}
