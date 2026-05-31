package com.urban.homeservices.repository;

import com.urban.homeservices.model.Booking;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface BookingRepository extends JpaRepository<Booking, Long> {
    List<Booking> findByCustomerIdOrderByCreatedAtDesc(Long customerId);
    List<Booking> findByProfessionalIdOrderByCreatedAtDesc(Long professionalId);
    List<Booking> findByStatus(String status);
    List<Booking> findAllByOrderByCreatedAtDesc();
}
