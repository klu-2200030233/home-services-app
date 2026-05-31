<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>UrbanHome | Admin Control Panel</title>
    <link rel="stylesheet" href="/css/style.css">
    <style>
        .admin-nav { display: flex; gap: 1rem; border-bottom: 1px solid var(--border-color); margin-bottom: 2rem; }
        .admin-tab { padding: 0.8rem 1.2rem; cursor: pointer; color: var(--text-muted); font-weight: 600; border-bottom: 2px solid transparent; }
        .admin-tab.active { color: var(--secondary); border-bottom-color: var(--secondary); }
        .tab-content { display: none; }
        .tab-content.active { display: block; }
    </style>
</head>
<body>

    <!-- Navigation -->
    <nav class="navbar glass">
        <a href="/" class="nav-brand">🏠 UrbanHome Admin</a>
        <ul class="nav-links">
            <li><a href="/">Home</a></li>
            <li><a href="/admin/dashboard" class="btn btn-secondary">Console</a></li>
            <li>
                <form action="/logout" method="post" style="display:inline;">
                    <button type="submit" class="btn btn-primary">Logout</button>
                </form>
            </li>
        </ul>
    </nav>

    <div class="dashboard-wrapper">
        
        <!-- Alerts -->
        <c:if test="${param.verified == 'true'}">
            <div class="alert alert-success">✔️ Professional account approved successfully!</div>
        </c:if>
        <c:if test="${param.rejected == 'true'}">
            <div class="alert alert-error">❌ Professional account rejected.</div>
        </c:if>
        <c:if test="${param.suspended == 'true'}">
            <div class="alert alert-error">⚠️ User account suspended.</div>
        </c:if>
        <c:if test="${param.unsuspended == 'true'}">
            <div class="alert alert-success">✔️ User account unsuspended.</div>
        </c:if>
        <c:if test="${param.complaintResolved == 'true'}">
            <div class="alert alert-success">✔️ Complaint ticket marked as Resolved.</div>
        </c:if>
        <c:if test="${param.categoryAdded == 'true'}">
            <div class="alert alert-success">✔️ New service category created.</div>
        </c:if>

        <div class="dashboard-header">
            <div class="welcome-text">
                <h1>Platform Control Center</h1>
                <p>Monitor registrations, check transactions, manage catalog services, and process user feedback.</p>
            </div>
        </div>

        <!-- Analytics Overview -->
        <div class="stats-grid">
            <div class="stat-card glass">
                <span class="stat-label">Total Platform Bookings</span>
                <span class="stat-value indigo">${totalBookings}</span>
            </div>
            <div class="stat-card glass">
                <span class="stat-label">Platform Gross Revenue</span>
                <span class="stat-value emerald">₹${totalRevenue}</span>
            </div>
            <div class="stat-card glass">
                <span class="stat-label">Total Customers</span>
                <span class="stat-value cyan">${totalCustomers}</span>
            </div>
            <div class="stat-card glass">
                <span class="stat-label">Pending Verifications</span>
                <span class="stat-value amber">${pendingProfessionals}</span>
            </div>
        </div>

        <!-- Dashboard Layout Tabs -->
        <div class="admin-nav">
            <div class="admin-tab active" onclick="switchAdminTab('verify-tab', this)">Verification Queue (${pendingProfessionals})</div>
            <div class="admin-tab" onclick="switchAdminTab('users-tab', this)">Manage Users (${users.size()})</div>
            <div class="admin-tab" onclick="switchAdminTab('bookings-tab', this)">Transactions Ledger</div>
            <div class="admin-tab" onclick="switchAdminTab('complaints-tab', this)">Complaints Portal (${complaints.size()})</div>
            <div class="admin-tab" onclick="switchAdminTab('catalog-tab', this)">Service Catalog (${categories.size()})</div>
        </div>

        <!-- Verification Queue -->
        <div class="tab-content active" id="verify-tab">
            <div class="panel glass">
                <h2 class="card-title">Pending Professional Verifications</h2>
                <div class="table-responsive">
                    <table class="table">
                        <thead>
                            <tr>
                                <th>Name</th>
                                <th>Email</th>
                                <th>Phone</th>
                                <th>Skills Category</th>
                                <th>Experience</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:set var="pendingProCount" value="0"/>
                            <c:forEach var="u" items="${users}">
                                <c:if test="${u.role == 'PROFESSIONAL' && u.status == 'PENDING_VERIFICATION'}">
                                    <c:set var="pendingProCount" value="${pendingProCount + 1}"/>
                                    <tr>
                                        <td><strong>${u.name}</strong> <br><span style="font-size:0.8rem; color:var(--text-muted);">${u.address}</span></td>
                                        <td>${u.email}</td>
                                        <td>${u.phone}</td>
                                        <td>
                                            <!-- Let's find skills or we will print pending -->
                                            Professional Account
                                        </td>
                                        <td>-</td>
                                        <td>
                                            <div style="display:flex; gap:0.5rem;">
                                                <form action="/admin/verify" method="post">
                                                    <input type="hidden" name="userId" value="${u.id}">
                                                    <button type="submit" class="btn btn-success" style="padding:0.4rem 0.8rem; font-size:0.8rem;">Approve</button>
                                                </form>
                                                <form action="/admin/reject" method="post">
                                                    <input type="hidden" name="userId" value="${u.id}">
                                                    <button type="submit" class="btn btn-danger" style="padding:0.4rem 0.8rem; font-size:0.8rem;">Reject</button>
                                                </form>
                                            </div>
                                        </td>
                                    </tr>
                                </c:if>
                            </c:forEach>
                            <c:if test="${pendingProCount == 0}">
                                <tr>
                                    <td colspan="6" style="text-align:center; padding:3rem; color:var(--text-muted);">
                                        No professional profiles are currently waiting for verification.
                                    </td>
                                </tr>
                            </c:if>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- Users Management -->
        <div class="tab-content" id="users-tab">
            <div class="panel glass">
                <h2 class="card-title">Manage Registered Accounts</h2>
                <div class="table-responsive">
                    <table class="table">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Name</th>
                                <th>Email</th>
                                <th>Phone</th>
                                <th>Role</th>
                                <th>Status</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="u" items="${users}">
                                <tr>
                                    <td>#${u.id}</td>
                                    <td><strong>${u.name}</strong><br><span style="font-size:0.8rem; color:var(--text-muted);">${u.address}</span></td>
                                    <td>${u.email}</td>
                                    <td>${u.phone}</td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${u.role == 'ADMIN'}">
                                                <span style="color:var(--primary); font-weight:700;">Admin</span>
                                            </c:when>
                                            <c:otherwise>
                                                ${u.role}
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${u.status == 'ACTIVE'}">
                                                <span class="badge badge-completed">Active</span>
                                            </c:when>
                                            <c:when test="${u.status == 'PENDING_VERIFICATION'}">
                                                <span class="badge badge-pending">Pending Review</span>
                                            </c:when>
                                            <c:when test="${u.status == 'REJECTED'}">
                                                <span class="badge badge-rejected">Rejected</span>
                                            </c:when>
                                            <c:when test="${u.status == 'SUSPENDED'}">
                                                <span class="badge badge-suspended">Suspended</span>
                                            </c:when>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <c:if test="${u.role != 'ADMIN'}">
                                            <c:choose>
                                                <c:when test="${u.status == 'SUSPENDED'}">
                                                    <form action="/admin/unsuspend" method="post">
                                                        <input type="hidden" name="userId" value="${u.id}">
                                                        <button type="submit" class="btn btn-success" style="padding:0.4rem 0.8rem; font-size:0.8rem;">Reactivate</button>
                                                    </form>
                                                </c:when>
                                                <c:otherwise>
                                                    <form action="/admin/suspend" method="post" onsubmit="return confirm('Suspend user accounts will block log-in access. Proceed?');">
                                                        <input type="hidden" name="userId" value="${u.id}">
                                                        <button type="submit" class="btn btn-danger" style="padding:0.4rem 0.8rem; font-size:0.8rem;">Suspend</button>
                                                    </form>
                                                </c:otherwise>
                                            </c:choose>
                                        </c:if>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- Bookings Ledger -->
        <div class="tab-content" id="bookings-tab">
            <div class="panel glass">
                <h2 class="card-title">All Service Bookings</h2>
                <div class="table-responsive">
                    <table class="table">
                        <thead>
                            <tr>
                                <th>Booking ID</th>
                                <th>Customer</th>
                                <th>Service Category</th>
                                <th>Assigned Pro</th>
                                <th>Time Slot</th>
                                <th>Price</th>
                                <th>Payment</th>
                                <th>Status</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="b" items="${bookings}">
                                <tr>
                                    <td>#${b.id}</td>
                                    <td><strong>${b.customer.name}</strong> <br><span style="font-size:0.8rem; color:var(--text-muted);">${b.customer.phone}</span></td>
                                    <td>${b.serviceCategory.icon} ${b.serviceCategory.name}</td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${not empty b.professional}">
                                                ${b.professional.name}
                                            </c:when>
                                            <c:otherwise>
                                                <span style="color:var(--text-muted); font-style:italic;">Not Assigned</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <fmt:parseDate value="${b.bookingDate}" pattern="yyyy-MM-dd'T'HH:mm" var="parsedDate" type="both" />
                                        <fmt:formatDate value="${parsedDate}" pattern="dd MMM yyyy" /> <br>
                                        <span style="font-size:0.8rem; color:var(--secondary);">${b.timeSlot}</span>
                                    </td>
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
                                </tr>
                            </c:forEach>
                            <c:if test="${empty bookings}">
                                <tr>
                                    <td colspan="8" style="text-align:center; padding:3rem; color:var(--text-muted);">
                                        No bookings recorded on the platform yet.
                                    </td>
                                </tr>
                            </c:if>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- Complaints tab -->
        <div class="tab-content" id="complaints-tab">
            <div class="panel glass">
                <h2 class="card-title">Customer Complaints & Dispute Tickets</h2>
                <div class="table-responsive">
                    <table class="table">
                        <thead>
                            <tr>
                                <th>Ticket ID</th>
                                <th>Booking ID</th>
                                <th>Filer</th>
                                <th>Issue Title</th>
                                <th>Explanation</th>
                                <th>Date Filed</th>
                                <th>Status</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="c" items="${complaints}">
                                <tr>
                                    <td>#${c.id}</td>
                                    <td>#${c.booking.id} (${c.booking.serviceCategory.name})</td>
                                    <td><strong>${c.user.name}</strong> <br><span style="font-size:0.8rem; color:var(--text-muted);">${c.user.phone}</span></td>
                                    <td><strong>${c.title}</strong></td>
                                    <td>${c.description}</td>
                                    <td>
                                        <fmt:parseDate value="${c.createdAt}" pattern="yyyy-MM-dd'T'HH:mm:ss" var="parsedCDate" type="both" />
                                        <fmt:formatDate value="${parsedCDate}" pattern="dd MMM yyyy HH:mm" />
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${c.status == 'PENDING'}">
                                                <span class="badge badge-pending">Open Ticket</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge badge-completed">Resolved</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <c:if test="${c.status == 'PENDING'}">
                                            <form action="/admin/resolve-complaint" method="post">
                                                <input type="hidden" name="complaintId" value="${c.id}">
                                                <button type="submit" class="btn btn-success" style="padding:0.4rem 0.8rem; font-size:0.8rem;">Resolve</button>
                                            </form>
                                        </c:if>
                                    </td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty complaints}">
                                <tr>
                                    <td colspan="8" style="text-align:center; padding:3rem; color:var(--text-muted);">
                                        Excellent! No active disputes or complaints.
                                    </td>
                                </tr>
                            </c:if>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- Catalog Categories -->
        <div class="tab-content" id="catalog-tab">
            <div class="dashboard-layout">
                
                <div>
                    <div class="panel glass">
                        <h2 class="card-title">Platform Service Catalog</h2>
                        <div class="table-responsive">
                            <table class="table">
                                <thead>
                                    <tr>
                                        <th>Icon</th>
                                        <th>Service Name</th>
                                        <th>Description</th>
                                        <th>Base Price</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="cat" items="${categories}">
                                        <tr>
                                            <td style="font-size:1.8rem;">${cat.icon}</td>
                                            <td><strong>${cat.name}</strong></td>
                                            <td style="font-size:0.85rem; color:var(--text-muted);">${cat.description}</td>
                                            <td>₹${cat.basePrice}</td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>

                <!-- Add Category Form Sidebar -->
                <div>
                    <div class="panel glass">
                        <h2 class="card-title">Add Service Type</h2>
                        <form action="/admin/add-category" method="post">
                            <div class="form-group">
                                <label for="catName">Category Name</label>
                                <input type="text" id="catName" name="name" class="form-control" placeholder="e.g. Appliance Repair" required>
                            </div>
                            <div class="form-group">
                                <label for="catIcon">Icon/Emoji representation</label>
                                <input type="text" id="catIcon" name="icon" class="form-control" placeholder="e.g. 🔌 or 🧹" required>
                            </div>
                            <div class="form-group">
                                <label for="catPrice">Base Booking Fee (₹)</label>
                                <input type="number" id="catPrice" name="basePrice" class="form-control" min="0" placeholder="e.g. 350" required>
                            </div>
                            <div class="form-group">
                                <label for="catDesc">Detailed Description</label>
                                <textarea id="catDesc" name="description" class="form-control" placeholder="Describe scope of work included in this service..." style="min-height:100px;" required></textarea>
                            </div>
                            <button type="submit" class="btn btn-primary" style="width:100%; padding:0.8rem; margin-top:1.5rem;">Create Category</button>
                        </form>
                    </div>
                </div>

            </div>
        </div>

    </div>

    <script>
        function switchAdminTab(tabId, el) {
            // Hide all tab contents
            const contents = document.querySelectorAll('.tab-content');
            contents.forEach(c => c.classList.remove('active'));

            // Deactivate all tab buttons
            const tabs = document.querySelectorAll('.admin-tab');
            tabs.forEach(t => t.classList.remove('active'));

            // Show selected content and activate button
            document.getElementById(tabId).classList.add('active');
            el.classList.add('active');
        }
    </script>
</body>
</html>
