package com.roudaina.babyCare.entity;


import com.roudaina.babyCare.Enum.HeartRateStatus;
import com.roudaina.babyCare.Enum.TemperatureStatus;
import jakarta.persistence.*;
import jakarta.validation.constraints.*;
import lombok.*;


import java.time.LocalDateTime;

@Entity
@Table(name = "health_records")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
public class HealthRecord {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "record_id")
    @EqualsAndHashCode.Include
    private Long id;





    @Min(value = 50, message = "Heart rate must be greater than 50")
    @Max(value = 200, message =("Heart rate must be less than 200"))
    @Column(name = "heartRate")
     private Integer heartRate;

    //Optional

    @Size(max = 1000, message = "Notes must be less than 1000 characters")
    @Column(name = "notes", columnDefinition = "TEXT")
    private String notes;



    @NotNull(message = "Recorded time is required")
    @Column(name = "record_date", nullable = false)
    private LocalDateTime recordedAt;


    @Column(name = "health_alert", length = 500)
    private String healthAlert;


    @DecimalMin(value = "30.0", message = "Temperature must be greater than 30")
    @DecimalMax(value = "45.0", message = "Temperature must be less than 45")
    @Digits(integer = 2, fraction = 2)
    @Column(name = "temperature", precision = 4, scale = 2)
    private Double temperature;




    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;


    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
        if (recordedAt == null) {
            recordedAt = LocalDateTime.now();
        }
    }
    //jpa realstionships
    @NotNull(message = "Baby ID is required")
    @Column(name = "baby_id", nullable = false)
    private Long babyId;

    // Status fields stored in database
    @Enumerated(EnumType.STRING)
    @Column(name="temperature_status")
    private TemperatureStatus temperatureStatus;


    @Enumerated(EnumType.STRING)
    @Column(name = "heart_rate_status")
    private HeartRateStatus heartRateStatus;



    // Helper method to calculate both statuses
    private void calculateStatuses() {
        this.temperatureStatus = calculateTemperatureStatus();
        this.heartRateStatus = calculateHeartRateStatus();
    }

    private TemperatureStatus calculateTemperatureStatus() {
        if (temperature == null) {
            return null;
        }
        if (temperature < 36.5) {
            return TemperatureStatus.LOW;
        } else if (temperature <= 37.5) {
            return TemperatureStatus.NORMAL;
        } else {
            return TemperatureStatus.HIGH;
        }
    }

    private HeartRateStatus calculateHeartRateStatus() {
        if (heartRate == null) {
            return null;
        }
        if (heartRate < 100) {
            return HeartRateStatus.LOW;
        } else if (heartRate <= 160) {
            return HeartRateStatus.NORMAL;
        } else {
            return HeartRateStatus.HIGH;
        }
    }


}
