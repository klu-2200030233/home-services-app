package com.urban.homeservices.repository;

import com.urban.homeservices.model.ProfessionalProfile;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface ProfessionalProfileRepository extends JpaRepository<ProfessionalProfile, Long> {
    List<ProfessionalProfile> findByAvailability(Boolean availability);
    List<ProfessionalProfile> findByUserStatus(String status);
    List<ProfessionalProfile> findByUserStatusAndAvailability(String status, Boolean availability);
    List<ProfessionalProfile> findBySkillsContainingIgnoreCase(String skill);
}
