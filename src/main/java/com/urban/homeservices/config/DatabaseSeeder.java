package com.urban.homeservices.config;

import com.urban.homeservices.model.*;
import com.urban.homeservices.repository.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;
import java.time.LocalDateTime;

@Component
public class DatabaseSeeder implements CommandLineRunner {

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private ProfessionalProfileRepository professionalProfileRepository;

    @Autowired
    private ServiceCategoryRepository serviceCategoryRepository;

    @Autowired
    private BookingRepository bookingRepository;

    @Autowired
    private ReviewRepository reviewRepository;

    @Override
    public void run(String... args) throws Exception {
        // 1. Seed Service Categories if empty
        if (serviceCategoryRepository.count() == 0) {
            seedServiceCategories();
        }

        // 2. Seed Users & Profiles if empty
        if (userRepository.count() == 0) {
            seedUsersAndProfiles();
        }
    }

    private void seedServiceCategories() {
        serviceCategoryRepository.save(ServiceCategory.builder()
                .name("Electrician")
                .description("Expert wiring, light installation, short circuit repairs, and appliance setup.")
                .icon("⚡")
                .basePrice(399.0)
                .build());

        serviceCategoryRepository.save(ServiceCategory.builder()
                .name("Plumber")
                .description("Leakage repair, pipe fittings, drain blockages, and bathroom installations.")
                .icon("🚰")
                .basePrice(299.0)
                .build());

        serviceCategoryRepository.save(ServiceCategory.builder()
                .name("AC Repair")
                .description("Air conditioner installation, servicing, filter cleaning, and gas refilling.")
                .icon("❄️")
                .basePrice(499.0)
                .build());

        serviceCategoryRepository.save(ServiceCategory.builder()
                .name("Beautician")
                .description("Home salon services: makeup, facial, hair care, massage, and pedicure.")
                .icon("💅")
                .basePrice(799.0)
                .build());

        serviceCategoryRepository.save(ServiceCategory.builder()
                .name("Cleaner")
                .description("Deep house cleaning, kitchen scrubbing, bathroom sanitization, and sofa vacuuming.")
                .icon("🧹")
                .basePrice(599.0)
                .build());

        serviceCategoryRepository.save(ServiceCategory.builder()
                .name("Carpenter")
                .description("Furniture repair, wooden fittings, door/window hinge fixing, and installations.")
                .icon("🔨")
                .basePrice(349.0)
                .build());

        serviceCategoryRepository.save(ServiceCategory.builder()
                .name("Painter")
                .description("Interior/exterior wall painting, wall putty, textures, and touch-ups.")
                .icon("🎨")
                .basePrice(999.0)
                .build());
    }

    private void seedUsersAndProfiles() {
        // Create Admin
        User admin = User.builder()
                .name("Platform Admin")
                .email("admin@urban.com")
                .password("admin123")
                .phone("9999999999")
                .address("HQ Delhi")
                .role("ADMIN")
                .status("ACTIVE")
                .build();
        userRepository.save(admin);

        // Create Customers
        User customer1 = User.builder()
                .name("Amit Sharma")
                .email("customer1@urban.com")
                .password("customer123")
                .phone("9876543210")
                .address("Sector 62, Noida, UP")
                .role("CUSTOMER")
                .status("ACTIVE")
                .build();
        userRepository.save(customer1);

        User customer2 = User.builder()
                .name("Priya Patel")
                .email("customer2@urban.com")
                .password("customer123")
                .phone("9876543211")
                .address("Indiranagar, Bangalore, KA")
                .role("CUSTOMER")
                .status("ACTIVE")
                .build();
        userRepository.save(customer2);

        // Create Professionals
        User proUser1 = User.builder()
                .name("Ramesh Kumar")
                .email("pro1@urban.com")
                .password("pro123")
                .phone("9876543212")
                .address("Rohini, Delhi")
                .role("PROFESSIONAL")
                .status("ACTIVE")
                .build();
        userRepository.save(proUser1);

        User proUser2 = User.builder()
                .name("Suresh Singh")
                .email("pro2@urban.com")
                .password("pro123")
                .phone("9876543213")
                .address("Koramangala, Bangalore")
                .role("PROFESSIONAL")
                .status("ACTIVE")
                .build();
        userRepository.save(proUser2);

        User proUser3 = User.builder()
                .name("Kavita Rao")
                .email("pro3@urban.com")
                .password("pro123")
                .phone("9876543214")
                .address("Andheri West, Mumbai")
                .role("PROFESSIONAL")
                .status("ACTIVE")
                .build();
        userRepository.save(proUser3);

        User proUser4 = User.builder()
                .name("Vikram Rathore")
                .email("pro4@urban.com")
                .password("pro123")
                .phone("9876543215")
                .address("Malviya Nagar, Jaipur")
                .role("PROFESSIONAL")
                .status("PENDING_VERIFICATION")
                .build();
        userRepository.save(proUser4);

        // Create Professional Profiles
        professionalProfileRepository.save(ProfessionalProfile.builder()
                .user(proUser1)
                .skills("Electrician")
                .experience(5)
                .bio("Experienced home electrician. Specialized in switchboards, fans, light fixtures, and smart home appliances wiring.")
                .rating(4.8)
                .earnings(1200.0)
                .availability(true)
                .build());

        professionalProfileRepository.save(ProfessionalProfile.builder()
                .user(proUser2)
                .skills("Plumber")
                .experience(7)
                .bio("Expert in toilet fittings, leakage repair, tap installations, blockages cleaning and kitchen sinks repair.")
                .rating(4.5)
                .earnings(850.0)
                .availability(true)
                .build());

        professionalProfileRepository.save(ProfessionalProfile.builder()
                .user(proUser3)
                .skills("Beautician")
                .experience(4)
                .bio("Certified beautician offering face grooming, waxing, hair spa, manicures, and wedding cosmetics at your home.")
                .rating(4.9)
                .earnings(2500.0)
                .availability(true)
                .build());

        professionalProfileRepository.save(ProfessionalProfile.builder()
                .user(proUser4)
                .skills("AC Repair")
                .experience(3)
                .bio("AC repair specialist. Offering filter replacement, gas charging, condenser repairs, and complete AC service.")
                .rating(0.0)
                .earnings(0.0)
                .availability(true)
                .build());

        // Get Service Categories
        ServiceCategory electricianCat = serviceCategoryRepository.findByName("Electrician").orElse(null);
        ServiceCategory beauticianCat = serviceCategoryRepository.findByName("Beautician").orElse(null);
        ServiceCategory plumberCat = serviceCategoryRepository.findByName("Plumber").orElse(null);

        // Seed Bookings and Reviews
        if (electricianCat != null && beauticianCat != null && plumberCat != null) {
            // Completed Booking 1
            Booking b1 = Booking.builder()
                    .customer(customer1)
                    .professional(proUser1)
                    .serviceCategory(electricianCat)
                    .bookingDate(LocalDateTime.now().minusDays(5))
                    .timeSlot("10:00 AM - 12:00 PM")
                    .status("COMPLETED")
                    .paymentStatus("PAID")
                    .price(electricianCat.getBasePrice())
                    .address(customer1.getAddress())
                    .build();
            bookingRepository.save(b1);

            reviewRepository.save(Review.builder()
                    .booking(b1)
                    .customer(customer1)
                    .professional(proUser1)
                    .rating(5)
                    .comment("Ramesh did an outstanding job fixing our chandelier! Very respectful, prompt, and well-behaved.")
                    .build());

            // Completed Booking 2
            Booking b2 = Booking.builder()
                    .customer(customer2)
                    .professional(proUser3)
                    .serviceCategory(beauticianCat)
                    .bookingDate(LocalDateTime.now().minusDays(2))
                    .timeSlot("02:00 PM - 04:00 PM")
                    .status("COMPLETED")
                    .paymentStatus("PAID")
                    .price(beauticianCat.getBasePrice())
                    .address(customer2.getAddress())
                    .build();
            bookingRepository.save(b2);

            reviewRepository.save(Review.builder()
                    .booking(b2)
                    .customer(customer2)
                    .professional(proUser3)
                    .rating(5)
                    .comment("Kavita was clean, wore a mask, and the service was extremely relaxing. Highly recommended!")
                    .build());

            // Pending Booking 3
            Booking b3 = Booking.builder()
                    .customer(customer1)
                    .professional(proUser2)
                    .serviceCategory(plumberCat)
                    .bookingDate(LocalDateTime.now().plusDays(1))
                    .timeSlot("12:00 PM - 02:00 PM")
                    .status("PENDING")
                    .paymentStatus("PENDING")
                    .price(plumberCat.getBasePrice())
                    .address(customer1.getAddress())
                    .build();
            bookingRepository.save(b3);
        }
    }
}
