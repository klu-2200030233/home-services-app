package com.urban.homeservices.model;

import jakarta.persistence.*;
import lombok.Data;

@Entity
@Table(name = "professionals")
@Data
public class Professional {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(unique = true, nullable = false)
    private String username;

    @Column(nullable = false)
    private String password;

    @Column(unique = true, nullable = false)
    private String email;

    @Column(nullable = false)
    private String fullName;

    private String phone;
    private String address;
    private String city;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "category_id")
    private ServiceCategory category;

    private int experienceYears;
    
    @Column(length = 1000)
    private String skillsDescription;

    private String status = "PENDING"; // PENDING, VERIFIED, REJECTED
    
    private boolean available = true;

    private double averageRating = 0.0;
    
    private int totalRatingsCount = 0;
}
