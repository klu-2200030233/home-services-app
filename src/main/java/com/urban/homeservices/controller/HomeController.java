package com.urban.homeservices.controller;

import com.urban.homeservices.model.ProfessionalProfile;
import com.urban.homeservices.model.ServiceCategory;
import com.urban.homeservices.model.User;
import com.urban.homeservices.repository.ProfessionalProfileRepository;
import com.urban.homeservices.repository.ServiceCategoryRepository;
import jakarta.servlet.http.HttpSession;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;
import java.util.List;
import java.util.stream.Collectors;

@Controller
public class HomeController {

    @Autowired
    private ServiceCategoryRepository serviceCategoryRepository;

    @Autowired
    private ProfessionalProfileRepository professionalProfileRepository;

    @GetMapping("/")
    public String home(HttpSession session, Model model) {
        User loggedInUser = (User) session.getAttribute("user");
        model.addAttribute("loggedInUser", loggedInUser);
        model.addAttribute("categories", serviceCategoryRepository.findAll());
        return "index";
    }

    @GetMapping("/login")
    public String loginPage(HttpSession session) {
        User loggedInUser = (User) session.getAttribute("user");
        if (loggedInUser != null) {
            if ("CUSTOMER".equals(loggedInUser.getRole())) {
                return "redirect:/customer/dashboard";
            } else if ("PROFESSIONAL".equals(loggedInUser.getRole())) {
                return "redirect:/professional/dashboard";
            } else if ("ADMIN".equals(loggedInUser.getRole())) {
                return "redirect:/admin/dashboard";
            }
        }
        return "login";
    }

    @GetMapping("/search")
    public String search(@RequestParam(value = "query", required = false) String query, Model model, HttpSession session) {
        User loggedInUser = (User) session.getAttribute("user");
        model.addAttribute("loggedInUser", loggedInUser);
        
        List<ServiceCategory> categories;
        if (query != null && !query.trim().isEmpty()) {
            categories = serviceCategoryRepository.findAll().stream()
                    .filter(c -> c.getName().toLowerCase().contains(query.toLowerCase()) || 
                                 c.getDescription().toLowerCase().contains(query.toLowerCase()))
                    .collect(Collectors.toList());
        } else {
            categories = serviceCategoryRepository.findAll();
        }
        
        model.addAttribute("categories", categories);
        model.addAttribute("query", query);
        return "index";
    }

    @GetMapping("/category")
    public String viewCategory(@RequestParam("id") Long categoryId, Model model, HttpSession session) {
        User loggedInUser = (User) session.getAttribute("user");
        model.addAttribute("loggedInUser", loggedInUser);

        ServiceCategory category = serviceCategoryRepository.findById(categoryId).orElse(null);
        if (category == null) {
            return "redirect:/";
        }

        // Find active, available professionals matching this category name
        List<ProfessionalProfile> professionals = professionalProfileRepository
                .findByUserStatusAndAvailability("ACTIVE", true)
                .stream()
                .filter(p -> p.getSkills() != null && p.getSkills().toLowerCase().contains(category.getName().toLowerCase()))
                .collect(Collectors.toList());

        model.addAttribute("category", category);
        model.addAttribute("professionals", professionals);
        return "booking";
    }
}
