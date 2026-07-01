<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User" %>
<%@ page import="model.Booking" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"OWNER".equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    Booking booking = (Booking) request.getAttribute("booking");
    Double platformFee = (Double) request.getAttribute("platformFee");
    Double sitterPayout = (Double) request.getAttribute("sitterPayout");

    if (booking == null) {
        response.sendRedirect(request.getContextPath() + "/BookingServlet");
        return;
    }
%>
<!DOCTYPE html>
<html class="light" lang="en">
    <head>
        <meta charset="utf-8"/>
        <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
        <title>Secure Checkout - PawStay</title>
        <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;700;800&display=swap" rel="stylesheet"/>
        <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&display=swap" rel="stylesheet"/>
        <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
    </head>
    <body style="background-color: #f8fafc; display: flex; flex-direction: column; min-height: 100vh;">

        <jsp:include page="navbar.jsp" />

        <main style="flex: 1; display: flex; justify-content: center; align-items: center; padding: 3rem 2rem;">
            <div style="max-width: 900px; width: 100%;">

                <div class="mb-4">
                    <h1 class="font-bold text-3xl" style="color: var(--color-primary);">Secure Checkout</h1>
                    <p class="text-muted">Complete your payment to confirm Booking #<%= booking.getBookingId()%></p>
                </div>

                <div style="display: grid; grid-template-columns: 1fr 1.2fr; gap: 2rem;">

                    <div class="card card-padding" style="background: white; border-top: 5px solid var(--color-primary); box-shadow: 0 4px 6px -1px rgba(0,0,0,0.1); border-radius: 12px; height: fit-content;">
                        <h3 class="font-bold text-lg border-bottom pb-3 mb-3">Order Summary</h3>

                        <div class="flex-row justify-between mb-2 text-sm text-muted">
                            <span>Check-in:</span>
                            <span class="font-bold text-main"><%= booking.getStartDate()%></span>
                        </div>
                        <div class="flex-row justify-between mb-4 text-sm text-muted">
                            <span>Check-out:</span>
                            <span class="font-bold text-main"><%= booking.getEndDate()%></span>
                        </div>

                        <div style="background-color: #f8fafc; padding: 1rem; border-radius: 8px; border: 1px solid #e2e8f0;">
                            <div class="flex-row justify-between mb-2">
                                <span class="text-sm">Sitter Service (90%)</span>
                                <span class="font-bold">RM <%= String.format("%.2f", sitterPayout)%></span>
                            </div>
                            <div class="flex-row justify-between mb-3 border-bottom pb-3">
                                <span class="text-sm">Platform Fee (10%)</span>
                                <span class="font-bold">RM <%= String.format("%.2f", platformFee)%></span>
                            </div>
                            <div class="flex-row justify-between align-center">
                                <span class="font-bold text-lg">Total</span>
                                <span class="font-bold text-2xl" style="color: var(--color-primary);">RM <%= String.format("%.2f", booking.getTotalPrice())%></span>
                            </div>
                        </div>
                    </div>

                    <div class="card card-padding" style="background: white; box-shadow: 0 4px 6px -1px rgba(0,0,0,0.1); border-radius: 12px;">
                        <h3 class="font-bold text-lg mb-4">Payment Details</h3>

                        <form action="<%= request.getContextPath() %>/ProcessPaymentServlet" method="POST" class="flex-col gap-4">
                            <input type="hidden" name="bookingId" value="<%= booking.getBookingId()%>">

                            <div class="form-group">
                                <label class="text-sm font-bold mb-1 block text-muted">Name on Card</label>
                                <input type="text" class="form-control" placeholder="e.g. Haris Farhan" required style="width: 100%; padding: 0.85rem; border-radius: 8px; border: 1px solid #e2e8f0; background-color: #f8fafc;">
                            </div>

                            <div class="form-group">
                                <label class="text-sm font-bold mb-1 block text-muted">Card Number</label>
                                <input type="text" class="form-control" placeholder="0000 0000 0000 0000" pattern="\d{16}" title="16 digit card number" maxlength="16" required style="width: 100%; padding: 0.85rem; border-radius: 8px; border: 1px solid #e2e8f0; background-color: #f8fafc; font-family: monospace; font-size: 1.1rem;">
                            </div>

                            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 1.5rem;">
                                <div class="form-group">
                                    <label class="text-sm font-bold mb-1 block text-muted">Expiry (MM/YY)</label>
                                    <input type="text" class="form-control" placeholder="MM/YY" pattern="\d{2}/\d{2}" title="MM/YY" maxlength="5" required style="width: 100%; padding: 0.85rem; border-radius: 8px; border: 1px solid #e2e8f0; background-color: #f8fafc;">
                                </div>
                                <div class="form-group">
                                    <label class="text-sm font-bold mb-1 block text-muted">CVV</label>
                                    <input type="password" class="form-control" placeholder="123" pattern="\d{3,4}" title="3 or 4 digit CVV" maxlength="4" required style="width: 100%; padding: 0.85rem; border-radius: 8px; border: 1px solid #e2e8f0; background-color: #f8fafc;">
                                </div>
                            </div>

                            <button type="submit" class="btn btn-block mt-4 font-bold" style="background-color: var(--color-primary); color: white; padding: 1.2rem; font-size: 1.1rem; border: none; border-radius: 8px; cursor: pointer;">
                                <span class="material-symbols-outlined" style="vertical-align: middle; margin-right: 5px;">lock</span> Pay RM <%= String.format("%.2f", booking.getTotalPrice())%>
                            </button>
                        </form>
                    </div>

                </div>
            </div>
        </main>

        <jsp:include page="footer.jsp" />
    </body>
</html>