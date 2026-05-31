package com.urban.homeservices.model;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Entity
@Table(name = "professional_profiles")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ProfessionalProfile {

    @Id
    private Long id;

    @OneToOne
    @MapsId
    @JoinColumn(name = "id")
    private User user;

    private String skills;

    private Integer experience;

    @Column(columnDefinition = "TEXT")
    private String bio;

    private Double rating;

    private Double earnings;

    private Boolean availability;

    @PrePersist
    protected void onCreate() {
        if (rating == null) rating = 0.0;
        if (earnings == null) earnings = 0.0;
        if (availability == null) availability = true;
    }
}
