package com.roudaina.babyCare.entity;

import com.roudaina.babyCare.Enum.Gender;
import jakarta.persistence.*;
import jakarta.validation.constraints.*;
import lombok.*;
import java.time.LocalDate;
import java.time.LocalDateTime;
@Entity
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Table(name = "babies")
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
public class Baby {
     @Id
     @Column(name = "baby_id")
     @GeneratedValue(strategy = GenerationType.IDENTITY)
     @EqualsAndHashCode.Include
    private Long id;



    @NotBlank(message = "Childs name is required")
    @Size(max = 100, message = "first Name must be less than 100 characters")
    @Column(name = "first_name", nullable = false, length = 100)
    private String firstName;



    @NotBlank(message = "Childs name is required")
    @Size(max = 100, message = "last Name must be less than 100 characters")
    @Column(name = "last_name", nullable = false, length = 100)
    private String lastName;

    @NotNull(message = "Gender is required")
    @Enumerated(EnumType.STRING)
    @Column(name = "gender", nullable = false)
    private Gender gender;


    @NotNull(message = "Date of birth is required")
    @Past(message = "Date of birth must be in the past ")
    @Column(name = "birth_date", nullable = false)
    private LocalDate birthDate;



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


    //jpa relationships
    @NotNull(message = "Parent ID is required")
    @Column(name = "parent_id", nullable = false)
    private Long parentId;

}
