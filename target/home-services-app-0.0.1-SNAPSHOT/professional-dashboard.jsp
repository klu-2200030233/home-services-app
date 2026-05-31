<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>UrbanHome | Professional Dashboard</title>
    <link rel="stylesheet" href="/css/style.css">
</head>
<body>

    <!-- Navigation -->
    <nav class="navbar glass">
        <a href="/" class="nav-brand">🏠 UrbanHome</a>
        <ul class="nav-links">
            <li><a href="/">Home</a></li>
            <li><a href="/professional/dashboard" class="btn btn-secondary">Workspace</a></li>
            <li>
                <form action="/logout" method="post" style="display:inline;">
                    <button type="submit" class="btn btn-primary">Logout</button>
                </form>
            </li>
        </ul>
    </nav>

    <div class="dashboard-wrapper">
        
        <!-- Verification Banner -->
        <c:choose>
            <c:when test="${professional.status == 'PENDING_VERIFICATION'}">
                <div class="alert alert-error" style="border-left-color:var(--warning); color:var(--warning); background:rgba(245,158,11,0.1);">
                    ⚠️ <strong>Profile Pending Verification:</strong> Your account is currently under review by our admin team. You will be able to accept service requests once approved.
                </div>
            </c:when>
            <c:when test="${professional.status == 'REJECTED'}">
                <div class="alert alert-error">
                    ⛔ <strong>Verification Rejected:</strong> Your profile verification has been rejected. Please contact administrator support.
                </div>
            </c:when>
        </c:choose>
        
        <c:if test="${param.profileUpdated == 'true'}">
            <div class="alert alert-success">✔️ Profile details updated successfully!</div>
        </c:if>

        <div class="dashboard-header">
            <div class="welcome-text">
                <h1>Hello, ${professional.name}!</h1>
                <p>Manage your availability, check new orders, and monitor your wallet.</p>
            </div>
            
            <div class="glass" style="padding: 0.8rem 1.5rem; display: flex; align-items: center; gap: 1rem; border-radius: 12px;">
                <span style="font-weight:600; font-size:0.9rem;">
                    Status: <span style="color: ${profile.availability ? 'var(--success)' : 'var(--text-muted)'}; font-weight:700;">
                        ${profile.availability ? 'ONLINE' : 'OFFLINE'}
                    </span>
                </span>
                <form action="/professional/toggle-availability" method="post" id="availForm">
                    <label class="switch">
                        <input type="checkbox" name="availToggle" ${profile.availability ? 'checked' : ''} onchange="document.getElementById('availForm').submit();" ${professional.status != 'ACTIVE' ? 'disabled' : ''}>
                        <span class="slider"></span>
                    </label>
                </form>
            </div>
        </div>

        <!-- Metric Widgets -->
        <div class="stats-grid">
            <div class="stat-card glass">
                <span class="stat-label">Total Earnings</span>
                <span class="stat-value emerald">₹${profile.earnings}</span>
            </div>
            <div class="stat-card glass">
                <span class="stat-label">Average Star Rating</span>
                <span class="stat-value amber">
                    <c:choose>
                        <c:when test="${profile.rating > 0}">
                            ${profile.rating} ⭐
                        </c:when>
                        <c:otherwise>
                            N/A
                        </c:otherwise>
                    </c:choose>
                </span>
            </div>
            <div class="stat-card glass">
                <span class="stat-label">Service Skill</span>
                <span class="stat-value indigo">${profile.skills}</span>
            </div>
        </div>

        <!-- Main Body Workspace -->
        <div class="dashboard-layout">
            
            <div>
                <!-- Incoming Requests (PENDING) -->
                <div class="panel glass">
                    <h2 class="card-title">New Booking Requests</h2>
                    <div class="table-responsive">
                        <table class="table">
                            <thead>
                                <tr>
                                    <th>ID</th>
                                    <th>Customer</th>
                                    <th>Service Location</th>
                                    <th>Booking Slot</th>
                                    <th>Price</th>
                                    <th>Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:set var="reqCount" value="0"/>
                                <c:forEach var="b" items="${bookings}">
                                    <c:if test="${b.status == 'PENDING'}">
                                        <c:set var="reqCount" value="${reqCount + 1}"/>
                                        <tr>
                                            <td>#${b.id}</td>
                                            <td>
                                                <strong>${b.customer.name}</strong> <br>
                                                <span style="font-size:0.8rem; color:var(--text-muted);">${b.customer.phone}</span>
                                            </td>
                                            <td>${b.address}</td>
                                            <td>
                                                <fmt:parseDate value="${b.bookingDate}" pattern="yyyy-MM-dd'T'HH:mm" var="parsedDate" type="both" />
                                                <fmt:formatDate value="${parsedDate}" pattern="dd MMM yyyy" /> <br>
                                                <span style="font-size:0.85rem; color:var(--secondary);">${b.timeSlot}</span>
                                            </td>
                                            <td>₹${b.price}</td>
                                            <td>
                                                <div style="display:flex; gap:0.5rem;">
                                                    <form action="/professional/accept" method="post">
                                                        <input type="hidden" name="bookingId" value="${b.id}">
                                                        <button type="submit" class="btn btn-success" style="padding:0.4rem 0.8rem; font-size:0.8rem;" ${professional.status != 'ACTIVE' ? 'disabled' : ''}>Accept</button>
                                                    </form>
                                                    <form action="/professional/reject" method="post">
                                                        <input type="hidden" name="bookingId" value="${b.id}">
                                                        <button type="submit" class="btn btn-danger" style="padding:0.4rem 0.8rem; font-size:0.8rem;" ${professional.status != 'ACTIVE' ? 'disabled' : ''}>Reject</button>
                                                    </form>
                                                </div>
                                            </td>
                                        </tr>
                                    </c:if>
                                </c:forEach>
                                <c:if test="${reqCount == 0}">
                                    <tr>
                                        <td colspan="6" style="text-align:center; padding:2rem; color:var(--text-muted);">
                                            No new requests at the moment.
                                        </td>
                                    </tr>
                                </c:if>
                            </tbody>
                        </table>
                    </div>
                </div>

                <!-- Accepted Bookings (ACTIVE SCHEDULE) -->
                <div class="panel glass">
                    <h2 class="card-title">Accepted Jobs (Active Schedule)</h2>
                    <div class="table-responsive">
                        <table class="table">
                            <thead>
                                <tr>
                                    <th>ID</th>
                                    <th>Customer Details</th>
                                    <th>Service Location</th>
                                    <th>Booking Slot</th>
                                    <th>Price</th>
                                    <th>Payment Status</th>
                                    <th>Action</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:set var="schedCount" value="0"/>
                                <c:forEach var="b" items="${bookings}">
                                    <c:if test="${b.status == 'ACCEPTED'}">
                                        <c:set var="schedCount" value="${schedCount + 1}"/>
                                        <tr>
                                            <td>#${b.id}</td>
                                            <td>
                                                <strong>${b.customer.name}</strong> <br>
                                                <span style="font-size:0.8rem; color:var(--text-muted);">${b.customer.phone}</span>
                                            </td>
                                            <td>${b.address}</td>
                                            <td>
                                                <fmt:parseDate value="${b.bookingDate}" pattern="yyyy-MM-dd'T'HH:mm" var="parsedDate" type="both" />
                                                <fmt:formatDate value="${parsedDate}" pattern="dd MMM yyyy" /> <br>
                                                <span style="font-size:0.85rem; color:var(--secondary);">${b.timeSlot}</span>
                                            </td>
                                            <td>₹${b.price}</td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${b.paymentStatus == 'PAID'}">
                                                        <span class="badge badge-completed">Paid</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="badge badge-pending">Cash / Pending</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>
                                                <form action="/professional/complete" method="post" onsubmit="return confirm('Confirm that you have completed this service successfully?');">
                                                    <input type="hidden" name="bookingId" value="${b.id}">
                                                    <button type="submit" class="btn btn-success" style="padding:0.4rem 0.8rem; font-size:0.8rem;">Complete Job</button>
                                                </form>
                                            </td>
                                        </tr>
                                    </c:if>
                                </c:forEach>
                                <c:if test="${schedCount == 0}">
                                    <tr>
                                        <td colspan="7" style="text-align:center; padding:2rem; color:var(--text-muted);">
                                            No active scheduled jobs. Accept new requests to see them here!
                                        </td>
                                    </tr>
                                </c:if>
                            </tbody>
                        </table>
                    </div>
                </div>

                <!-- History Logs & Reviews -->
                <div class="panel glass">
                    <h2 class="card-title">Completed Work & Reviews</h2>
                    <div style="display:flex; flex-direction:column; gap:1rem;">
                        <c:forEach var="rev" items="${reviews}">
                            <div class="glass" style="padding:1.5rem; border-radius:12px; background:rgba(255,255,255,0.01);">
                                <div style="display:flex; justify-content:between; align-items:center; margin-bottom:0.5rem; width:100%;">
                                    <strong style="color:var(--text-primary);">${rev.customer.name}</strong>
                                    <span style="color:var(--warning); font-weight:700;">
                                        <c:forEach begin="1" end="${rev.rating}">⭐</c:forEach>
                                    </span>
                                </div>
                                <p style="font-size:0.9rem; color:var(--text-muted); italic; margin-bottom:0.5rem;">"${rev.comment}"</p>
                                <span style="font-size:0.75rem; color:var(--text-muted);">Booking #${rev.booking.id} | service: ${rev.booking.serviceCategory.name}</span>
                            </div>
                        </c:forEach>
                        <c:if test="${empty reviews}">
                            <div style="text-align:center; padding:2rem; color:var(--text-muted);">
                                No reviews received yet.
                            </div>
                        </c:if>
                    </div>
                </div>

            </div>

            <!-- Profile Sidebar Editor -->
            <div>
                <div class="panel glass">
                    <h2 class="card-title">Profile Settings</h2>
                    <form action="/professional/update-profile" method="post">
                        <div class="form-group">
                            <label>Service Category</label>
                            <input type="text" class="form-control" value="${profile.skills}" disabled style="background:rgba(255, 255, 255, 0.01);">
                            <input type="hidden" name="skills" value="${profile.skills}">
                            <span style="font-size:0.75rem; color:var(--text-muted);">Contact admin to change service category.</span>
                        </div>
                        <div class="form-group">
                            <label for="profExp">Experience (Years)</label>
                            <input type="number" id="profExp" name="experience" class="form-control" value="${profile.experience}" min="0" required>
                        </div>
                        <div class="form-group">
                            <label for="profBio">Professional Bio / Intro</label>
                            <textarea id="profBio" name="bio" class="form-control" style="min-height:150px;" required>${profile.bio}</textarea>
                        </div>
                        <button type="submit" class="btn btn-primary" style="width:100%; padding:0.8rem; margin-top:1.5rem;">Update Info</button>
                    </form>
                </div>
            </div>

        </div>
    </div>

</body>
</html>
