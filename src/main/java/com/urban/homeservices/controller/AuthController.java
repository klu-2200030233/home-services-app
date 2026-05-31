package com.urban.homeservices.controller;

import com.urban.homeservices.model.ProfessionalProfile;
import com.urban.homeservices.model.User;
import com.urban.homeservices.repository.ProfessionalProfileRepository;
import com.urban.homeservices.repository.UserRepository;
import jakarta.servlet.http.HttpSession;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import java.util.Optional;

@Controller
public class AuthController {

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private ProfessionalProfileRepository professionalProfileRepository;

    @PostMapping("/register")
    public String registerUser(
            @RequestParam("name") String name,
            @RequestParam("email") String email,
            @RequestParam("password") String password,
            @RequestParam("phone") String phone,
            @RequestParam("address") String address,
            @RequestParam("role") String role,
            @RequestParam(value = "skills", required = false) String skills,
            @RequestParam(value = "experience", required = false) Integer experience,
            @RequestParam(value = "bio", required = false) String bio,
            Model model) {

        // Check if email already exists
        if (userRepository.findByEmail(email).isPresent()) {
            model.addAttribute("registerError", "Email is already registered!");
            return "login";
        }

        // Set status
        String status = "ACTIVE";
        if ("PROFESSIONAL".equals(role)) {
            status = "PENDING_VERIFICATION";
        }

        User user = User.builder()
                .name(name)
                .email(email)
                .password(password) // Raw password for simple mockup
                .phone(phone)
                .address(address)
                .role(role)
                .status(status)
                .build();

        User savedUser = userRepository.save(user);

        if ("PROFESSIONAL".equals(role)) {
            ProfessionalProfile profile = ProfessionalProfile.builder()
                    .user(savedUser)
                    .skills(skills)
                    .experience(experience != null ? experience : 0)
                    .bio(bio != null ? bio : "")
                    .rating(0.0)
                    .earnings(0.0)
                    .availability(true)
                    .build();
            professionalProfileRepository.save(profile);
            model.addAttribute("registerSuccess", "Registration successful! Admin verification is pending.");
        } else {
            model.addAttribute("registerSuccess", "Registration successful! Please login.");
        }

        return "login";
    }

    @PostMapping("/login")
    public String loginUser(
            @RequestParam("email") String email,
            @RequestParam("password") String password,
            HttpSession session,
            Model model) {

        Optional<User> userOpt = userRepository.findByEmail(email);

        if (userOpt.isPresent()) {
            User user = userOpt.get();
            if (user.getPassword().equals(password)) {
                if ("SUSPENDED".equals(user.getStatus())) {
                    model.addAttribute("loginError", "Your account has been suspended. Contact support.");
                    return "login";
                }
                
                session.setAttribute("user", user);
                
                if ("CUSTOMER".equals(user.getRole())) {
                    return "redirect:/customer/dashboard";
                } else if ("PROFESSIONAL".equals(user.getRole())) {
                    return "redirect:/professional/dashboard";
                } else if ("ADMIN".equals(user.getRole())) {
                    return "redirect:/admin/dashboard";
                }
            }
        }

        model.addAttribute("loginError", "Invalid email or password!");
        return "login";
    }

    @PostMapping("/logout")
    public String logoutUser(HttpSession session) {
        session.invalidate();
        return "redirect:/";
    }
}
