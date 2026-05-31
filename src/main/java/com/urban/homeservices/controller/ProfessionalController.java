package com.urban.homeservices.controller;

import com.urban.homeservices.model.*;
import com.urban.homeservices.repository.*;
import jakarta.servlet.http.HttpSession;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import java.util.List;

@Controller
@RequestMapping("/professional")
public class ProfessionalController {

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private ProfessionalProfileRepository professionalProfileRepository;

    @Autowired
    private BookingRepository bookingRepository;

    @Autowired
    private ReviewRepository reviewRepository;

    private User getAuthenticatedProfessional(HttpSession session) {
        User user = (User) session.getAttribute("user");
        if (user != null && "PROFESSIONAL".equals(user.getRole())) {
            return user;
        }
        return null;
    }

    @GetMapping("/dashboard")
    public String dashboard(HttpSession session, Model model) {
        User professional = getAuthenticatedProfessional(session);
        if (professional == null) {
            return "redirect:/login";
        }

        ProfessionalProfile profile = professionalProfileRepository.findById(professional.getId()).orElse(null);
        List<Booking> bookings = bookingRepository.findByProfessionalIdOrderByCreatedAtDesc(professional.getId());
        List<Review> reviews = reviewRepository.findByProfessionalIdOrderByCreatedAtDesc(professional.getId());

        model.addAttribute("professional", professional);
        model.addAttribute("profile", profile);
        model.addAttribute("bookings", bookings);
        model.addAttribute("reviews", reviews);

        return "professional-dashboard";
    }

    @PostMapping("/toggle-availability")
    public String toggleAvailability(HttpSession session) {
        User professional = getAuthenticatedProfessional(session);
        if (professional == null) {
            return "redirect:/login";
        }

        ProfessionalProfile profile = professionalProfileRepository.findById(professional.getId()).orElse(null);
        if (profile != null) {
            profile.setAvailability(!profile.getAvailability());
            professionalProfileRepository.save(profile);
        }

        return "redirect:/professional/dashboard";
    }

    @PostMapping("/accept")
    public String acceptBooking(@RequestParam("bookingId") Long bookingId, HttpSession session) {
        User professional = getAuthenticatedProfessional(session);
        if (professional == null) {
            return "redirect:/login";
        }

        Booking booking = bookingRepository.findById(bookingId).orElse(null);
        if (booking != null && booking.getProfessional().getId().equals(professional.getId()) && "PENDING".equals(booking.getStatus())) {
            booking.setStatus("ACCEPTED");
            bookingRepository.save(booking);
        }

        return "redirect:/professional/dashboard";
    }

    @PostMapping("/reject")
    public String rejectBooking(@RequestParam("bookingId") Long bookingId, HttpSession session) {
        User professional = getAuthenticatedProfessional(session);
        if (professional == null) {
            return "redirect:/login";
        }

        Booking booking = bookingRepository.findById(bookingId).orElse(null);
        if (booking != null && booking.getProfessional().getId().equals(professional.getId()) && "PENDING".equals(booking.getStatus())) {
            booking.setStatus("REJECTED");
            bookingRepository.save(booking);
        }

        return "redirect:/professional/dashboard";
    }

    @PostMapping("/complete")
    public String completeBooking(@RequestParam("bookingId") Long bookingId, HttpSession session) {
        User professional = getAuthenticatedProfessional(session);
        if (professional == null) {
            return "redirect:/login";
        }

        Booking booking = bookingRepository.findById(bookingId).orElse(null);
        if (booking != null && booking.getProfessional().getId().equals(professional.getId()) && "ACCEPTED".equals(booking.getStatus())) {
            booking.setStatus("COMPLETED");
            bookingRepository.save(booking);

            // Add booking price to professional earnings
            ProfessionalProfile profile = professionalProfileRepository.findById(professional.getId()).orElse(null);
            if (profile != null) {
                profile.setEarnings(profile.getEarnings() + booking.getPrice());
                professionalProfileRepository.save(profile);
            }
        }

        return "redirect:/professional/dashboard";
    }

    @PostMapping("/update-profile")
    public String updateProfile(
            @RequestParam("skills") String skills,
            @RequestParam("experience") Integer experience,
            @RequestParam("bio") String bio,
            HttpSession session) {

        User professional = getAuthenticatedProfessional(session);
        if (professional == null) {
            return "redirect:/login";
        }

        ProfessionalProfile profile = professionalProfileRepository.findById(professional.getId()).orElse(null);
        if (profile != null) {
            profile.setSkills(skills);
            profile.setExperience(experience);
            profile.setBio(bio);
            professionalProfileRepository.save(profile);
        }

        return "redirect:/professional/dashboard?profileUpdated=true";
    }
}
