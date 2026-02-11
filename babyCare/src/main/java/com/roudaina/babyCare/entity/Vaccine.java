package com.roudaina.babyCare.entity;

import jakarta.persistence.*;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.time.LocalDateTime;
import java.util.List;


@Entity
@Table(name = "vaccines")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
public class Vaccine {


    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "vaccine_id")
    @EqualsAndHashCode.Include
    private Long id;

    @NotBlank(message = "Vaccine name is required")
    @Size(max = 100, message = "Vaccine name must be less than 100 characters")
    @Column(name = "vaccine_name", unique = true, nullable = false, length = 100)
    private String name;


    @Size(max = 1000, message = "Description must be less than 1000 characters")
    @Column(name = "description", columnDefinition = "TEXT")
    private String description;


    @NotNull(message = "Number of required doses is required")
    @Min(value = 1, message = "Number of doses must be at least 1")
    @Column(name = "required_doses", nullable = false)
    private int requiredDoses;



    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;



    //العمر الموصى به للتلقيح  لتسهيل حساب عمر الطفل و المقارنة نحتاجه بعدين في ربط العمر باللقاح المناسب
    @NotNull(message = "Recommended age in months is required")
    @Min(value = 0)
    @Column(name = "recommended_age_months", nullable = false)
    private Integer recommendedAgeMonths;


    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
    }




}


