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
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.util.List;

@Controller
@RequestMapping("/customer")
public class CustomerController {

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private ServiceCategoryRepository serviceCategoryRepository;

    @Autowired
    private BookingRepository bookingRepository;

    @Autowired
    private ReviewRepository reviewRepository;

    @Autowired
    private ComplaintRepository complaintRepository;

    @Autowired
    private ProfessionalProfileRepository professionalProfileRepository;

    private User getAuthenticatedCustomer(HttpSession session) {
        User user = (User) session.getAttribute("user");
        if (user != null && "CUSTOMER".equals(user.getRole())) {
            return user;
        }
        return null;
    }

    @GetMapping("/dashboard")
    public String dashboard(HttpSession session, Model model) {
        User customer = getAuthenticatedCustomer(session);
        if (customer == null) {
            return "redirect:/login";
        }

        List<Booking> bookings = bookingRepository.findByCustomerIdOrderByCreatedAtDesc(customer.getId());
        model.addAttribute("bookings", bookings);
        model.addAttribute("customer", customer);
        return "customer-dashboard";
    }

    @PostMapping("/book")
    public String createBooking(
            @RequestParam("categoryId") Long categoryId,
            @RequestParam("professionalId") Long professionalId,
            @RequestParam("date") String dateStr,
            @RequestParam("timeSlot") String timeSlot,
            @RequestParam("address") String address,
            HttpSession session,
            Model model) {

        User customer = getAuthenticatedCustomer(session);
        if (customer == null) {
            return "redirect:/login";
        }

        ServiceCategory category = serviceCategoryRepository.findById(categoryId).orElse(null);
        User professional = userRepository.findById(professionalId).orElse(null);

        if (category == null || professional == null) {
            model.addAttribute("error", "Invalid category or professional chosen.");
            return "redirect:/";
        }

        LocalDate localDate = LocalDate.parse(dateStr);
        LocalDateTime bookingDateTime = LocalDateTime.of(localDate, LocalTime.MIDNIGHT);

        Booking booking = Booking.builder()
                .customer(customer)
                .professional(professional)
                .serviceCategory(category)
                .bookingDate(bookingDateTime)
                .timeSlot(timeSlot)
                .status("PENDING")
                .paymentStatus("PENDING")
                .price(category.getBasePrice())
                .address(address)
                .build();

        Booking savedBooking = bookingRepository.save(booking);

        return "redirect:/customer/payment?bookingId=" + savedBooking.getId();
    }

    @GetMapping("/payment")
    public String paymentPage(@RequestParam("bookingId") Long bookingId, HttpSession session, Model model) {
        User customer = getAuthenticatedCustomer(session);
        if (customer == null) {
            return "redirect:/login";
        }

        Booking booking = bookingRepository.findById(bookingId).orElse(null);
        if (booking == null || !booking.getCustomer().getId().equals(customer.getId())) {
            return "redirect:/customer/dashboard";
        }

        model.addAttribute("booking", booking);
        return "payment";
    }

    @PostMapping("/pay")
    public String processPayment(
            @RequestParam("bookingId") Long bookingId,
            @RequestParam("cardNumber") String cardNumber,
            HttpSession session) {

        User customer = getAuthenticatedCustomer(session);
        if (customer == null) {
            return "redirect:/login";
        }

        Booking booking = bookingRepository.findById(bookingId).orElse(null);
        if (booking != null && booking.getCustomer().getId().equals(customer.getId())) {
            booking.setPaymentStatus("PAID");
            bookingRepository.save(booking);
        }

        return "redirect:/customer/dashboard?paymentSuccess=true";
    }

    @PostMapping("/cancel")
    public String cancelBooking(@RequestParam("bookingId") Long bookingId, HttpSession session) {
        User customer = getAuthenticatedCustomer(session);
        if (customer == null) {
            return "redirect:/login";
        }

        Booking booking = bookingRepository.findById(bookingId).orElse(null);
        if (booking != null && booking.getCustomer().getId().equals(customer.getId()) && "PENDING".equals(booking.getStatus())) {
            booking.setStatus("CANCELLED");
            bookingRepository.save(booking);
        }

        return "redirect:/customer/dashboard";
    }

    @PostMapping("/rate")
    public String rateProfessional(
            @RequestParam("bookingId") Long bookingId,
            @RequestParam("rating") Integer rating,
            @RequestParam("comment") String comment,
            HttpSession session) {

        User customer = getAuthenticatedCustomer(session);
        if (customer == null) {
            return "redirect:/login";
        }

        Booking booking = bookingRepository.findById(bookingId).orElse(null);
        if (booking != null && booking.getCustomer().getId().equals(customer.getId()) && "COMPLETED".equals(booking.getStatus())) {
            // Check if already reviewed
            List<Review> existingReviews = reviewRepository.findByBookingId(bookingId);
            if (existingReviews.isEmpty()) {
                Review review = Review.builder()
                        .booking(booking)
                        .customer(customer)
                        .professional(booking.getProfessional())
                        .rating(rating)
                        .comment(comment)
                        .build();

                reviewRepository.save(review);

                // Recalculate average rating for the professional
                List<Review> allProReviews = reviewRepository.findByProfessionalIdOrderByCreatedAtDesc(booking.getProfessional().getId());
                double avgRating = allProReviews.stream()
                        .mapToInt(Review::getRating)
                        .average()
                        .orElse(0.0);

                ProfessionalProfile profile = professionalProfileRepository.findById(booking.getProfessional().getId()).orElse(null);
                if (profile != null) {
                    profile.setRating(Math.round(avgRating * 10.0) / 10.0); // round to 1 decimal place
                    professionalProfileRepository.save(profile);
                }
            }
        }

        return "redirect:/customer/dashboard?reviewSubmitted=true";
    }

    @PostMapping("/complaint")
    public String fileComplaint(
            @RequestParam("bookingId") Long bookingId,
            @RequestParam("title") String title,
            @RequestParam("description") String description,
            HttpSession session) {

        User customer = getAuthenticatedCustomer(session);
        if (customer == null) {
            return "redirect:/login";
        }

        Booking booking = bookingRepository.findById(bookingId).orElse(null);
        if (booking != null && booking.getCustomer().getId().equals(customer.getId())) {
            Complaint complaint = Complaint.builder()
                    .booking(booking)
                    .user(customer)
                    .title(title)
                    .description(description)
                    .status("PENDING")
                    .build();

            complaintRepository.save(complaint);
        }

        return "redirect:/customer/dashboard?complaintSubmitted=true";
    }
}
