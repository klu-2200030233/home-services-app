<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>UrbanHome | Secure Payment</title>
    <link rel="stylesheet" href="/css/style.css">
</head>
<body>

    <!-- Navigation -->
    <nav class="navbar glass">
        <a href="/" class="nav-brand">🏠 UrbanHome</a>
        <ul class="nav-links">
            <li><a href="/">Home</a></li>
            <li><a href="/customer/dashboard" class="btn btn-secondary">Cancel Checkout</a></li>
        </ul>
    </nav>

    <div class="checkout-container glass">
        <h2 style="margin-bottom: 0.5rem; text-align: center;">Secure Gateway Payment</h2>
        <p style="color:var(--text-muted); font-size:0.9rem; text-align: center; margin-bottom: 2rem;">Booking Order #${booking.id} - ${booking.serviceCategory.name}</p>

        <!-- Simulated Visual Card -->
        <div class="card-preview">
            <div style="display:flex; justify-content:space-between; align-items:center;">
                <div class="card-chip"></div>
                <span style="font-weight:800; font-style:italic; font-size:1.1rem; color:rgba(255,255,255,0.7);">VISA</span>
            </div>
            
            <div class="card-num" id="cardNumDisplay">•••• •••• •••• ••••</div>
            
            <div class="card-bottom">
                <div>
                    <span style="font-size:0.6rem; color:rgba(255,255,255,0.6); display:block;">Card Holder</span>
                    <strong id="cardNameDisplay">YOUR NAME</strong>
                </div>
                <div>
                    <span style="font-size:0.6rem; color:rgba(255,255,255,0.6); display:block;">Expires</span>
                    <strong id="cardExpiryDisplay">MM/YY</strong>
                </div>
            </div>
        </div>

        <!-- Checkout Form -->
        <form action="/customer/pay" method="post">
            <input type="hidden" name="bookingId" value="${booking.id}">

            <div class="form-group">
                <label for="cNum">Card Number</label>
                <input type="text" id="cNum" name="cardNumber" class="form-control" placeholder="4111 2222 3333 4444" minlength="16" maxlength="19" required oninput="updateCardNumber(this.value)">
            </div>

            <div class="form-group">
                <label for="cName">Card Holder Name</label>
                <input type="text" id="cName" name="cardHolder" class="form-control" placeholder="John Doe" required oninput="updateCardName(this.value)">
            </div>

            <div style="display:grid; grid-template-columns: 1fr 1fr; gap: 1rem;">
                <div class="form-group">
                    <label for="cExp">Expiry Date</label>
                    <input type="text" id="cExp" name="cardExpiry" class="form-control" placeholder="MM/YY" maxlength="5" required oninput="updateCardExpiry(this.value)">
                </div>
                <div class="form-group">
                    <label for="cCvv">CVV Code</label>
                    <input type="password" id="cCvv" name="cardCvv" class="form-control" placeholder="•••" maxlength="3" required>
                </div>
            </div>

            <div style="margin-top:2rem; border-top:1px solid var(--border-color); padding-top:1.5rem; display:flex; justify-content:space-between; align-items:center;">
                <div>
                    <span style="color:var(--text-muted); font-size:0.85rem; display:block;">Total Price</span>
                    <strong style="font-size:1.4rem; color:var(--success);">₹${booking.price}</strong>
                </div>
                <button type="submit" class="btn btn-primary" style="padding:0.9rem 2rem;">Authorize Payment</button>
            </div>
        </form>
    </div>

    <script>
        function updateCardNumber(val) {
            // Remove non-digit characters
            let digits = val.replace(/\D/g, '');
            // Format into groups of 4
            let formatted = '';
            for(let i=0; i<digits.length; i++) {
                if(i > 0 && i % 4 === 0) formatted += ' ';
                formatted += digits[i];
            }
            document.getElementById('cNum').value = formatted;
            
            // Update preview
            let display = formatted;
            if(display.length === 0) display = '•••• •••• •••• ••••';
            document.getElementById('cardNumDisplay').innerText = display;
        }

        function updateCardName(val) {
            let name = val.toUpperCase();
            if(name.length === 0) name = 'YOUR NAME';
            document.getElementById('cardNameDisplay').innerText = name;
        }

        function updateCardExpiry(val) {
            // Format MM/YY
            let clean = val.replace(/\D/g, '');
            if(clean.length > 2) {
                clean = clean.substring(0,2) + '/' + clean.substring(2,4);
            }
            document.getElementById('cExp').value = clean;
            
            let display = clean;
            if(display.length === 0) display = 'MM/YY';
            document.getElementById('cardExpiryDisplay').innerText = display;
        }
    </script>
</body>
</html>
