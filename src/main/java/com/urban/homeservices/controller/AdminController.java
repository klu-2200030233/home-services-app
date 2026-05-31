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
@RequestMapping("/admin")
public class AdminController {

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private ProfessionalProfileRepository professionalProfileRepository;

    @Autowired
    private BookingRepository bookingRepository;

    @Autowired
    private ComplaintRepository complaintRepository;

    @Autowired
    private ServiceCategoryRepository serviceCategoryRepository;

    private User getAuthenticatedAdmin(HttpSession session) {
        User user = (User) session.getAttribute("user");
        if (user != null && "ADMIN".equals(user.getRole())) {
            return user;
        }
        return null;
    }

    @GetMapping("/dashboard")
    public String dashboard(HttpSession session, Model model) {
        User admin = getAuthenticatedAdmin(session);
        if (admin == null) {
            return "redirect:/login";
        }

        // Metrics Calculation
        long totalCustomers = userRepository.findByRole("CUSTOMER").size();
        List<User> professionals = userRepository.findByRole("PROFESSIONAL");
        long totalProfessionals = professionals.size();
        long pendingProfessionals = userRepository.findByRoleAndStatus("PROFESSIONAL", "PENDING_VERIFICATION").size();
        
        List<Booking> allBookings = bookingRepository.findAllByOrderByCreatedAtDesc();
        long totalBookings = allBookings.size();
        
        double totalRevenue = allBookings.stream()
                .filter(b -> "PAID".equals(b.getPaymentStatus()) || "COMPLETED".equals(b.getStatus()))
                .mapToDouble(Booking::getPrice)
                .sum();

        // Data lists
        List<User> allUsers = userRepository.findAll();
        List<Complaint> allComplaints = complaintRepository.findAllByOrderByCreatedAtDesc();
        List<ServiceCategory> allCategories = serviceCategoryRepository.findAll();

        model.addAttribute("admin", admin);
        model.addAttribute("totalCustomers", totalCustomers);
        model.addAttribute("totalProfessionals", totalProfessionals);
        model.addAttribute("pendingProfessionals", pendingProfessionals);
        model.addAttribute("totalBookings", totalBookings);
        model.addAttribute("totalRevenue", totalRevenue);
        
        model.addAttribute("users", allUsers);
        model.addAttribute("bookings", allBookings);
        model.addAttribute("complaints", allComplaints);
        model.addAttribute("categories", allCategories);

        return "admin-dashboard";
    }

    @PostMapping("/verify")
    public String verifyProfessional(@RequestParam("userId") Long userId, HttpSession session) {
        User admin = getAuthenticatedAdmin(session);
        if (admin == null) {
            return "redirect:/login";
        }

        User user = userRepository.findById(userId).orElse(null);
        if (user != null && "PROFESSIONAL".equals(user.getRole())) {
            user.setStatus("ACTIVE");
            userRepository.save(user);
        }

        return "redirect:/admin/dashboard?verified=true";
    }

    @PostMapping("/reject")
    public String rejectProfessional(@RequestParam("userId") Long userId, HttpSession session) {
        User admin = getAuthenticatedAdmin(session);
        if (admin == null) {
            return "redirect:/login";
        }

        User user = userRepository.findById(userId).orElse(null);
        if (user != null && "PROFESSIONAL".equals(user.getRole())) {
            user.setStatus("REJECTED");
            userRepository.save(user);
        }

        return "redirect:/admin/dashboard?rejected=true";
    }

    @PostMapping("/suspend")
    public String suspendUser(@RequestParam("userId") Long userId, HttpSession session) {
        User admin = getAuthenticatedAdmin(session);
        if (admin == null) {
            return "redirect:/login";
        }

        User user = userRepository.findById(userId).orElse(null);
        if (user != null && !"ADMIN".equals(user.getRole())) {
            user.setStatus("SUSPENDED");
            userRepository.save(user);
        }

        return "redirect:/admin/dashboard?suspended=true";
    }

    @PostMapping("/unsuspend")
    public String unsuspendUser(@RequestParam("userId") Long userId, HttpSession session) {
        User admin = getAuthenticatedAdmin(session);
        if (admin == null) {
            return "redirect:/login";
        }

        User user = userRepository.findById(userId).orElse(null);
        if (user != null && "SUSPENDED".equals(user.getStatus())) {
            user.setStatus("ACTIVE");
            userRepository.save(user);
        }

        return "redirect:/admin/dashboard?unsuspended=true";
    }

    @PostMapping("/resolve-complaint")
    public String resolveComplaint(@RequestParam("complaintId") Long complaintId, HttpSession session) {
        User admin = getAuthenticatedAdmin(session);
        if (admin == null) {
            return "redirect:/login";
        }

        Complaint complaint = complaintRepository.findById(complaintId).orElse(null);
        if (complaint != null) {
            complaint.setStatus("RESOLVED");
            complaintRepository.save(complaint);
        }

        return "redirect:/admin/dashboard?complaintResolved=true";
    }

    @PostMapping("/add-category")
    public String addCategory(
            @RequestParam("name") String name,
            @RequestParam("description") String description,
            @RequestParam("icon") String icon,
            @RequestParam("basePrice") Double basePrice,
            HttpSession session) {

        User admin = getAuthenticatedAdmin(session);
        if (admin == null) {
            return "redirect:/login";
        }

        if (serviceCategoryRepository.findByName(name).isEmpty()) {
            ServiceCategory category = ServiceCategory.builder()
                    .name(name)
                    .description(description)
                    .icon(icon)
                    .basePrice(basePrice)
                    .build();
            serviceCategoryRepository.save(category);
        }

        return "redirect:/admin/dashboard?categoryAdded=true";
    }
}
