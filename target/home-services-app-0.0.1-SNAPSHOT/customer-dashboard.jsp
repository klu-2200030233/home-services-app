<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>UrbanHome | Customer Dashboard</title>
    <link rel="stylesheet" href="/css/style.css">
</head>
<body>

    <!-- Navigation -->
    <nav class="navbar glass">
        <a href="/" class="nav-brand">🏠 UrbanHome</a>
        <ul class="nav-links">
            <li><a href="/">Home</a></li>
            <li><a href="/customer/dashboard" class="btn btn-secondary">Dashboard</a></li>
            <li>
                <form action="/logout" method="post" style="display:inline;">
                    <button type="submit" class="btn btn-primary">Logout</button>
                </form>
            </li>
        </ul>
    </nav>

    <div class="dashboard-wrapper">
        <!-- Messages -->
        <c:if test="${param.paymentSuccess == 'true'}">
            <div class="alert alert-success">💳 Payment processed successfully! Your service booking is confirmed.</div>
        </c:if>
        <c:if test="${param.reviewSubmitted == 'true'}">
            <div class="alert alert-success">⭐ Thank you! Your review has been submitted successfully.</div>
        </c:if>
        <c:if test="${param.complaintSubmitted == 'true'}">
            <div class="alert alert-success">⚖️ Support ticket submitted. Our admin will look into it shortly.</div>
        </c:if>

        <div class="dashboard-header">
            <div class="welcome-text">
                <h1>Welcome back, ${customer.name}!</h1>
                <p>Track your bookings, make payments, and manage your home services.</p>
            </div>
            <div>
                <a href="/" class="btn btn-primary">+ Book New Service</a>
            </div>
        </div>

        <!-- Dashboard Widgets -->
        <div class="stats-grid">
            <div class="stat-card glass">
                <span class="stat-label">Total Appointments</span>
                <span class="stat-value indigo">${bookings.size()}</span>
            </div>
            <div class="stat-card glass">
                <span class="stat-label">Active Bookings</span>
                <span class="stat-value cyan">
                    <c:set var="activeCount" value="0"/>
                    <c:forEach var="b" items="${bookings}">
                        <c:if test="${b.status == 'PENDING' || b.status == 'ACCEPTED'}">
                            <c:set var="activeCount" value="${activeCount + 1}"/>
                        </c:if>
                    </c:forEach>
                    ${activeCount}
                </span>
            </div>
            <div class="stat-card glass">
                <span class="stat-label">Completed Services</span>
                <span class="stat-value emerald">
                    <c:set var="completedCount" value="0"/>
                    <c:forEach var="b" items="${bookings}">
                        <c:if test="${b.status == 'COMPLETED'}">
                            <c:set var="completedCount" value="${completedCount + 1}"/>
                        </c:if>
                    </c:forEach>
                    ${completedCount}
                </span>
            </div>
        </div>

        <!-- Bookings Section -->
        <div class="panel glass">
            <h2 class="card-title">Your Booking Ledger</h2>
            
            <div class="table-responsive">
                <table class="table">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Service</th>
                            <th>Professional</th>
                            <th>Schedule Date</th>
                            <th>Time Slot</th>
                            <th>Price</th>
                            <th>Payment Status</th>
                            <th>Booking Status</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="b" items="${bookings}">
                            <tr>
                                <td>#${b.id}</td>
                                <td><strong>${b.serviceCategory.icon} ${b.serviceCategory.name}</strong></td>
                                <td>
                                    <c:choose>
                                        <c:when test="${not empty b.professional}">
                                            ${b.professional.name} <br>
                                            <span style="font-size:0.8rem; color:var(--text-muted);">${b.professional.phone}</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span style="color:var(--text-muted); font-style:italic;">Not Assigned</span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <fmt:parseDate value="${b.bookingDate}" pattern="yyyy-MM-dd'T'HH:mm" var="parsedDate" type="both" />
                                    <fmt:formatDate value="${parsedDate}" pattern="dd MMM yyyy" />
                                </td>
                                <td>${b.timeSlot}</td>
                                <td>₹${b.price}</td>
                                <td>
                                    <c:choose>
                                        <c:when test="${b.paymentStatus == 'PAID'}">
                                            <span class="badge badge-completed">Paid</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge badge-pending">Pending</span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${b.status == 'PENDING'}">
                                            <span class="badge badge-pending">Pending Approval</span>
                                        </c:when>
                                        <c:when test="${b.status == 'ACCEPTED'}">
                                            <span class="badge badge-accepted">Accepted</span>
                                        </c:when>
                                        <c:when test="${b.status == 'COMPLETED'}">
                                            <span class="badge badge-completed">Completed</span>
                                        </c:when>
                                        <c:when test="${b.status == 'REJECTED'}">
                                            <span class="badge badge-rejected">Rejected</span>
                                        </c:when>
                                        <c:when test="${b.status == 'CANCELLED'}">
                                            <span class="badge badge-cancelled">Cancelled</span>
                                        </c:when>
                                    </c:choose>
                                </td>
                                <td>
                                    <div style="display:flex; gap:0.5rem; flex-wrap:wrap;">
                                        <c:if test="${b.paymentStatus == 'PENDING' && b.status != 'CANCELLED' && b.status != 'REJECTED'}">
                                            <a href="/customer/payment?bookingId=${b.id}" class="btn btn-success" style="padding:0.4rem 0.8rem; font-size:0.8rem;">Pay Now</a>
                                        </c:if>
                                        
                                        <c:if test="${b.status == 'PENDING'}">
                                            <form action="/customer/cancel" method="post" onsubmit="return confirm('Are you sure you want to cancel this booking?');">
                                                <input type="hidden" name="bookingId" value="${b.id}">
                                                <button type="submit" class="btn btn-danger" style="padding:0.4rem 0.8rem; font-size:0.8rem;">Cancel</button>
                                            </form>
                                        </c:if>
                                        
                                        <c:if test="${b.status == 'COMPLETED'}">
                                            <button type="button" class="btn btn-primary" style="padding:0.4rem 0.8rem; font-size:0.8rem;" onclick="openReviewModal('${b.id}', '${b.professional.name}')">Rate Job</button>
                                        </c:if>
                                        
                                        <c:if test="${b.status != 'CANCELLED'}">
                                            <button type="button" class="btn btn-secondary" style="padding:0.4rem 0.8rem; font-size:0.8rem; border-color:var(--danger); color:var(--danger);" onclick="openComplaintModal('${b.id}', '${b.serviceCategory.name}')">Raise Issue</button>
                                        </c:if>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty bookings}">
                            <tr>
                                <td colspan="9" style="text-align:center; padding:3rem; color:var(--text-muted);">
                                    You have no service bookings yet. Click "+ Book New Service" to start!
                                </td>
                            </tr>
                        </c:if>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- Review Rating Modal -->
    <div class="modal" id="reviewModal">
        <div class="modal-content glass">
            <span class="close-modal" onclick="closeModal('reviewModal')">&times;</span>
            <h2 style="margin-bottom:1.5rem;">Rate Professional</h2>
            <p style="color:var(--text-muted); margin-bottom:1.5rem;" id="reviewModalProName"></p>
            
            <form action="/customer/rate" method="post">
                <input type="hidden" name="bookingId" id="reviewBookingId">
                <div class="form-group">
                    <label for="ratingSelect">Select Rating</label>
                    <select name="rating" id="ratingSelect" class="form-control" required>
                        <option value="5">⭐⭐⭐⭐⭐ (Excellent)</option>
                        <option value="4">⭐⭐⭐⭐ (Good)</option>
                        <option value="3">⭐⭐⭐ (Average)</option>
                        <option value="2">⭐⭐ (Fair)</option>
                        <option value="1">⭐ (Poor)</option>
                    </select>
                </div>
                <div class="form-group">
                    <label for="reviewComment">Comments / Feedback</label>
                    <textarea name="comment" id="reviewComment" class="form-control" placeholder="Write about your experience with this service professional..." required></textarea>
                </div>
                <button type="submit" class="btn btn-primary" style="width:100%; padding:0.8rem; margin-top:1rem;">Submit Review</button>
            </form>
        </div>
    </div>

    <!-- Complaint Support Modal -->
    <div class="modal" id="complaintModal">
        <div class="modal-content glass">
            <span class="close-modal" onclick="closeModal('complaintModal')">&times;</span>
            <h2 style="margin-bottom:1.5rem;">Raise a Dispute / Issue</h2>
            <p style="color:var(--text-muted); margin-bottom:1.5rem;" id="complaintModalService"></p>
            
            <form action="/customer/complaint" method="post">
                <input type="hidden" name="bookingId" id="complaintBookingId">
                <div class="form-group">
                    <label for="complaintTitle">Nature of Complaint</label>
                    <input type="text" name="title" id="complaintTitle" class="form-control" placeholder="e.g. Delayed service, Overcharged, Damaged properties" required>
                </div>
                <div class="form-group">
                    <label for="complaintDesc">Explain in Detail</label>
                    <textarea name="description" id="complaintDesc" class="form-control" placeholder="Describe the issue you experienced. Our admin team will investigate." required></textarea>
                </div>
                <button type="submit" class="btn btn-danger" style="width:100%; padding:0.8rem; margin-top:1rem;">Submit Support Ticket</button>
            </form>
        </div>
    </div>

    <script>
        function openReviewModal(bookingId, proName) {
            document.getElementById('reviewBookingId').value = bookingId;
            document.getElementById('reviewModalProName').innerText = "Service provider: " + proName;
            document.getElementById('reviewModal').classList.add('show');
        }

        function openComplaintModal(bookingId, serviceName) {
            document.getElementById('complaintBookingId').value = bookingId;
            document.getElementById('complaintModalService').innerText = "Booking Service: " + serviceName + " (#" + bookingId + ")";
            document.getElementById('complaintModal').classList.add('show');
        }

        function closeModal(modalId) {
            document.getElementById(modalId).classList.remove('show');
        }
    </script>
</body>
</html>
