<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>UrbanHome | Login & Register</title>
    <link rel="stylesheet" href="/css/style.css">
    <style>
        .hidden { display: none; }
    </style>
</head>
<body>

    <nav class="navbar glass">
        <a href="/" class="nav-brand">🏠 UrbanHome</a>
        <ul class="nav-links">
            <li><a href="/">Home</a></li>
            <li><a href="/login" class="btn btn-primary">Login</a></li>
        </ul>
    </nav>

    <div class="auth-wrapper">
        <div class="auth-container glass">
            
            <div class="auth-tabs">
                <div class="auth-tab active" id="loginTabBtn" onclick="showTab('login')">Sign In</div>
                <div class="auth-tab" id="registerTabBtn" onclick="showTab('register')">Sign Up</div>
            </div>

            <!-- Error and Success Messages -->
            <c:if test="${not empty loginError}">
                <div class="alert alert-error">${loginError}</div>
            </c:if>
            <c:if test="${not empty registerError}">
                <div class="alert alert-error">${registerError}</div>
            </c:if>
            <c:if test="${not empty registerSuccess}">
                <div class="alert alert-success">${registerSuccess}</div>
            </c:if>

            <!-- Login Form -->
            <div id="loginFormSection">
                <form action="/login" method="post">
                    <div class="form-group">
                        <label for="loginEmail">Email Address</label>
                        <input type="email" id="loginEmail" name="email" class="form-control" placeholder="name@domain.com" required>
                    </div>
                    <div class="form-group">
                        <label for="loginPassword">Password</label>
                        <input type="password" id="loginPassword" name="password" class="form-control" placeholder="••••••••" required>
                    </div>
                    <button type="submit" class="btn btn-primary" style="width: 100%; padding: 0.9rem; margin-top: 1.5rem;">Sign In</button>
                </form>
            </div>

            <!-- Register Form -->
            <div id="registerFormSection" class="hidden">
                <form action="/register" method="post">
                    <div class="form-group">
                        <label for="regName">Full Name</label>
                        <input type="text" id="regName" name="name" class="form-control" placeholder="John Doe" required>
                    </div>
                    <div class="form-group">
                        <label for="regEmail">Email Address</label>
                        <input type="email" id="regEmail" name="email" class="form-control" placeholder="john@domain.com" required>
                    </div>
                    <div class="form-group">
                        <label for="regPassword">Password</label>
                        <input type="password" id="regPassword" name="password" class="form-control" placeholder="••••••••" required>
                    </div>
                    <div class="form-group">
                        <label for="regPhone">Phone Number</label>
                        <input type="text" id="regPhone" name="phone" class="form-control" placeholder="9876543210" required>
                    </div>
                    <div class="form-group">
                        <label for="regAddress">Home Address / Base Location</label>
                        <input type="text" id="regAddress" name="address" class="form-control" placeholder="Apt, Street, City" required>
                    </div>
                    <div class="form-group">
                        <label for="regRole">Register As</label>
                        <select id="regRole" name="role" class="form-control" onchange="toggleRoleFields(this.value)" required>
                            <option value="CUSTOMER">Customer (Looking for services)</option>
                            <option value="PROFESSIONAL">Professional (Providing services)</option>
                        </select>
                    </div>

                    <!-- Professional Specific Fields -->
                    <div id="professionalFields" class="hidden">
                        <div class="form-group">
                            <label for="regSkills">Skill Category / Core Skill</label>
                            <select id="regSkills" name="skills" class="form-control">
                                <option value="Electrician">Electrician</option>
                                <option value="Plumber">Plumber</option>
                                <option value="AC Repair">AC Repair</option>
                                <option value="Beautician">Beautician</option>
                                <option value="Cleaner">Cleaner</option>
                                <option value="Carpenter">Carpenter</option>
                                <option value="Painter">Painter</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label for="regExp">Years of Experience</label>
                            <input type="number" id="regExp" name="experience" class="form-control" min="0" placeholder="e.g. 5">
                        </div>
                        <div class="form-group">
                            <label for="regBio">Short Biography / Introduction</label>
                            <textarea id="regBio" name="bio" class="form-control" placeholder="Describe your experience, specialities and training..."></textarea>
                        </div>
                    </div>

                    <button type="submit" class="btn btn-primary" style="width: 100%; padding: 0.9rem; margin-top: 1.5rem;">Create Account</button>
                </form>
            </div>

        </div>
    </div>

    <script>
        function showTab(tab) {
            const loginBtn = document.getElementById('loginTabBtn');
            const regBtn = document.getElementById('registerTabBtn');
            const loginForm = document.getElementById('loginFormSection');
            const regForm = document.getElementById('registerFormSection');

            if (tab === 'login') {
                loginBtn.classList.add('active');
                regBtn.classList.remove('active');
                loginForm.classList.remove('hidden');
                regForm.classList.add('hidden');
            } else {
                regBtn.classList.add('active');
                loginBtn.classList.remove('active');
                regForm.classList.remove('hidden');
                loginForm.classList.add('hidden');
            }
        }

        function toggleRoleFields(role) {
            const proFields = document.getElementById('professionalFields');
            const regSkills = document.getElementById('regSkills');
            const regExp = document.getElementById('regExp');
            
            if (role === 'PROFESSIONAL') {
                proFields.classList.remove('hidden');
                regSkills.setAttribute('required', 'required');
                regExp.setAttribute('required', 'required');
            } else {
                proFields.classList.add('hidden');
                regSkills.removeAttribute('required');
                regExp.removeAttribute('required');
            }
        }

        // Keep active tab state in case of redirect errors
        <c:if test="${not empty registerError || not empty registerSuccess}">
            showTab('register');
        </c:if>
    </script>
</body>
</html>
