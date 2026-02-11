package com.roudaina.babyCare.entity;

import jakarta.persistence.*;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.*;

import java.time.LocalDateTime;


@Entity
@Table(name = "parents")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor

@Builder
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
public class Parent {

    @Id
     @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "parent_id")
    @EqualsAndHashCode.Include
    private Long id;



     @Size(max = 100,message = "Name must be less than 100 charaacters")
     @NotBlank(message = "Name is required")
    @Column(name = "name",nullable = false,length = 100)
    private String name;



    @Email(message = "invalid email address")
    @NotBlank(message = "email is required")
    @Column(name = "email",unique = true,nullable = false,length = 100)
    private String email;



    @NotBlank(message = "password is required")
    @Size(min = 6,message = "password must be at least 6 characters")
    @Column(name = "password",nullable = false)
    private String password;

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



}
