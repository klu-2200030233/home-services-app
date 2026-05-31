<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>UrbanHome | Trusted Professional Home Services</title>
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

    <!-- Hero Section -->
    <header class="hero">
        <h1>Professional services at your doorstep</h1>
        <p>Book verified electricians, plumbers, beauticians, cleaners, and more. Transparent pricing and instant slot booking.</p>
        
        <div class="search-container">
            <form action="/search" method="get">
                <input type="text" name="query" class="search-box" placeholder="What service are you looking for? (e.g. Electrician, Cleaner)" value="${query}">
                <button type="submit" class="search-btn">Search</button>
            </form>
        </div>
    </header>

    <!-- Categories Section -->
    <main class="categories-section">
        <h2 class="section-title">Explore Services</h2>
        
        <div class="grid-categories">
            <c:forEach var="cat" items="${categories}">
                <div class="category-card glass" onclick="window.location.href='/category?id=${cat.id}'">
                    <div class="category-icon">${cat.icon}</div>
                    <h3>${cat.name}</h3>
                    <p>${cat.description}</p>
                    <div class="category-price">Starts at ₹${cat.basePrice}</div>
                </div>
            </c:forEach>
            <c:if test="${empty categories}">
                <div class="glass" style="grid-column: 1/-1; padding: 3rem; text-align: center; color: var(--text-muted);">
                    No services found matching "${query}". Try searching something else!
                </div>
            </c:if>
        </div>
    </main>

    <!-- Visual details section -->
    <section class="categories-section" style="margin-top: 5rem; border-top: 1px solid var(--border-color); padding-top: 5rem; padding-bottom: 5rem;">
        <h2 class="section-title">Why Choose UrbanHome?</h2>
        <div class="grid-categories" style="margin-top: 3rem;">
            <div class="glass" style="padding: 2rem; border-radius: 16px; text-align: left;">
                <h3 style="color: var(--secondary); margin-bottom: 1rem;">🛡️ Verified Experts</h3>
                <p style="color: var(--text-muted);">Every professional on our platform undergoes a rigorous background check and verification process by our admin panel.</p>
            </div>
            <div class="glass" style="padding: 2rem; border-radius: 16px; text-align: left;">
                <h3 style="color: var(--primary); margin-bottom: 1rem;">⏱️ Flexible Scheduling</h3>
                <p style="color: var(--text-muted);">Pick any time slot that fits your lifestyle. Our professionals will arrive exactly at your selected hour.</p>
            </div>
            <div class="glass" style="padding: 2rem; border-radius: 16px; text-align: left;">
                <h3 style="color: var(--success); margin-bottom: 1rem;">💰 Secured Checkout</h3>
                <p style="color: var(--text-muted);">Safe transactions through simulated gateway credentials. Book now, cancel easily before the appointment.</p>
            </div>
        </div>
    </section>

</body>
</html>
