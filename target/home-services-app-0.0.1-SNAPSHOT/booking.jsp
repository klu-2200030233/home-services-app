<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>UrbanHome | Book ${category.name}</title>
    <link rel="stylesheet" href="/css/style.css">
</head>
<body>

    <!-- Navigation -->
    <nav class="navbar glass">
        <a href="/" class="nav-brand">🏠 UrbanHome</a>
        <ul class="nav-links">
            <li><a href="/">Home</a></li>
            <c:choose>
                <c:when test="${not empty sessionScope.user}">
                    <c:choose>
                        <c:when test="${sessionScope.user.role == 'CUSTOMER'}">
                            <li><a href="/customer/dashboard" class="btn btn-secondary">Dashboard</a></li>
                        </c:when>
                        <c:when test="${sessionScope.user.role == 'PROFESSIONAL'}">
                            <li><a href="/professional/dashboard" class="btn btn-secondary">Dashboard</a></li>
                        </c:when>
                        <c:when test="${sessionScope.user.role == 'ADMIN'}">
                            <li><a href="/admin/dashboard" class="btn btn-secondary">Admin Panel</a></li>
                        </c:when>
                    </c:choose>
                    <li>
                        <form action="/logout" method="post" style="display:inline;">
                            <button type="submit" class="btn btn-primary">Logout</button>
                        </form>
                    </li>
                </c:when>
                <c:otherwise>
                    <li><a href="/login" class="btn btn-primary">Login / Sign Up</a></li>
                </c:otherwise>
            </c:choose>
        </ul>
    </nav>

    <!-- Main Booking Section -->
    <div class="booking-grid">
        
        <!-- Left: Service details & Providers -->
        <div>
            <div class="panel glass" style="margin-bottom:2rem;">
                <div style="font-size:3rem; margin-bottom:1rem;">${category.icon}</div>
                <h1 style="font-size:2.2rem; margin-bottom:1rem;">${category.name} Services</h1>
                <p style="color:var(--text-muted); font-size:1.1rem; margin-bottom:1.5rem;">${category.description}</p>
                <div style="font-weight:700; color:var(--secondary); font-size:1.4rem;">Base Booking Fee: ₹${category.basePrice}</div>
            </div>

            <h2 style="font-size:1.6rem; margin-bottom:1.5rem;">Available Service Providers</h2>
            <div style="display:flex; flex-direction:column;">
                <c:forEach var="pro" items="${professionals}">
                    <div class="professional-item glass">
                        <div class="professional-info">
                            <span class="pro-name">${pro.user.name}</span>
                            <span class="pro-skills">Experience: ${pro.experience} Years | ${pro.skills}</span>
                            <p style="font-size:0.85rem; color:var(--text-muted); margin-top:0.5rem; line-height:1.4;">${pro.bio}</p>
                        </div>
                        <div style="text-align:right; display:flex; flex-direction:column; gap:0.5rem; justify-content:center; align-items:flex-end;">
                            <span class="pro-rating">
                                <c:choose>
                                    <c:when test="${pro.rating > 0}">
                                        ⭐ ${pro.rating}
                                    </c:when>
                                    <c:otherwise>
                                        ⭐ New
                                    </c:otherwise>
                                </c:choose>
                            </span>
                            <!-- Click handler to select provider -->
                            <button type="button" class="btn btn-secondary" style="padding:0.4rem 0.8rem; font-size:0.8rem;" onclick="selectProfessional('${pro.user.id}', '${pro.user.name}')">Select</button>
                        </div>
                    </div>
                </c:forEach>
                <c:if test="${empty professionals}">
                    <div class="glass" style="padding:3rem; text-align:center; color:var(--text-muted);">
                        No professionals are online for this category right now. Please check back later.
                    </div>
                </c:if>
            </div>
        </div>

        <!-- Right: Schedule & Address Form -->
        <div>
            <div class="panel glass" style="position:sticky; top:100px;">
                <h2 class="card-title">Schedule Appointment</h2>
                
                <c:choose>
                    <c:when test="${empty sessionScope.user}">
                        <div style="text-align:center; padding:2rem 0;">
                            <p style="color:var(--text-muted); margin-bottom:1.5rem;">You need to log in as a customer to book services.</p>
                            <a href="/login" class="btn btn-primary" style="width:100%; padding:0.8rem;">Login to Book</a>
                        </div>
                    </c:when>
                    <c:when test="${sessionScope.user.role != 'CUSTOMER'}">
                        <div style="text-align:center; padding:2rem 0; color:var(--danger);">
                            ⚠️ Logged in as ${sessionScope.user.role}. Bookings are only available for Customer accounts.
                        </div>
                    </c:when>
                    <c:otherwise>
                        <form action="/customer/book" method="post">
                            <input type="hidden" name="categoryId" value="${category.id}">
                            
                            <!-- Selected Professional -->
                            <div class="form-group">
                                <label for="proSelect">Selected Expert</label>
                                <select id="proSelect" name="professionalId" class="form-control" required>
                                    <option value="">-- Choose an Expert --</option>
                                    <c:forEach var="pro" items="${professionals}">
                                        <option value="${pro.user.id}">${pro.user.name} (Exp: ${pro.experience} yrs)</option>
                                    </c:forEach>
                                </select>
                            </div>

                            <!-- Appointment Date -->
                            <div class="form-group">
                                <label for="bookDate">Select Date</label>
                                <input type="date" id="bookDate" name="date" class="form-control" required>
                            </div>

                            <!-- Time Slot -->
                            <div class="form-group">
                                <label for="bookSlot">Select Preferred Time Slot</label>
                                <select id="bookSlot" name="timeSlot" class="form-control" required>
                                    <option value="09:00 AM - 11:00 AM">09:00 AM - 11:00 AM</option>
                                    <option value="11:00 AM - 01:00 PM">11:00 AM - 01:00 PM</option>
                                    <option value="01:00 PM - 03:00 PM">01:00 PM - 03:00 PM</option>
                                    <option value="03:00 PM - 05:00 PM">03:00 PM - 05:00 PM</option>
                                    <option value="05:00 PM - 07:00 PM">05:00 PM - 07:00 PM</option>
                                </select>
                            </div>

                            <!-- Address -->
                            <div class="form-group">
                                <label for="bookAddress">Service Address</label>
                                <textarea id="bookAddress" name="address" class="form-control" placeholder="Apt, Street, City" required>${sessionScope.user.address}</textarea>
                            </div>

                            <button type="submit" class="btn btn-primary" style="width:100%; padding:0.9rem; margin-top:1.5rem;">Confirm & Proceed to Payment</button>
                        </form>
                    </c:otherwise>
                </c:choose>

            </div>
        </div>

    </div>

    <script>
        // Set minimum date input to today
        document.getElementById('bookDate').min = new Date().toISOString().split('T')[0];

        function selectProfessional(id, name) {
            const selectEl = document.getElementById('proSelect');
            if (selectEl) {
                selectEl.value = id;
            }
        }
    </script>
</body>
</html>
