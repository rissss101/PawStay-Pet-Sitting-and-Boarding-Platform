<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User" %>
<%@ page import="model.serviceListing" %>
<%@ page import="model.Booking" %>
<%@ page import="model.Review" %>
<%@ page import="dao.serviceListingDAO" %>
<%@ page import="dao.BookingDAO" %>
<%@ page import="dao.ReviewDAO" %>
<%@ page import="java.util.List" %>
<%
    // ==========================================
    // PREVENT BROWSER CACHING (SECURITY FIX)
    // ==========================================
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate"); // HTTP 1.1
    response.setHeader("Pragma", "no-cache"); // HTTP 1.0
    response.setDateHeader("Expires", 0); // Proxies

    // Use Fully Qualified Name to avoid import conflicts
    User user = (User) session.getAttribute("user");

    if (user == null || !"OWNER".equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    // Fetch Dynamic Data
    serviceListingDAO listingDAO = new serviceListingDAO();
    // 1. Fetch the Owner's Address coordinates safely
    dao.AddressDAO addrDAO = new dao.AddressDAO();
    model.Address ownerAddr = addrDAO.getAddressByUserId(user.getUserId());

    double ownerLat = 0.0;
    double ownerLon = 0.0;

    if (ownerAddr != null) {
        ownerLat = ownerAddr.getLatitude();
        ownerLon = ownerAddr.getLongitude();
    }

    // 2. Define the pet type (If you have a Pet table, fetch it here. Otherwise, set a default for now)
    String ownerPetType = "Cat";

    // 3. NOW call the method and pass in the 3 required arguments!
    List<serviceListing> topSitters = listingDAO.getRecommendedSitters(ownerLat, ownerLon, ownerPetType);

    BookingDAO bookingDAO = new BookingDAO();
    List<Booking> myBookings = bookingDAO.getBookingsForOwner(user.getUserId()); // Fetches owner's bookings

    // Initialize ReviewDAO once to use inside our loop
    ReviewDAO reviewDAO = new ReviewDAO();
%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="utf-8"/>
        <meta content="width=device-width, initial-scale=1.0" name="viewport"/>
        <title>PawStay Pet Owner Dashboard</title>

        <!-- Fonts & Icons -->
        <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;700;800&family=Noto+Sans:wght@400;500;700&display=swap" rel="stylesheet"/>
        <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&display=swap" rel="stylesheet"/>

        <!-- Global CSS -->
        <link rel="stylesheet" href="<%= request.getContextPath()%>/style.css">
    </head>
    <body>

        <style>
            @keyframes slideUp {
                from {
                    opacity: 0;
                    transform: translateY(20px);
                }
                to {
                    opacity: 1;
                    transform: translateY(0);
                }
            }
        </style>

        <div class="page-wrapper">
            <jsp:include page="navbar.jsp" />

            <!-- Main Content -->
            <main class="container main-content" style="margin-top: 2rem; margin-bottom: 2rem;">
                <div class="dashboard-grid">

                    <!-- Left Column (Main) -->
                    <div class="flex-col gap-2">

                        <!-- Welcome Banner -->
                        <div class="welcome-card" style="display: flex; align-items: center; justify-content: flex-start; gap: 1.5rem;">

                            <!-- The Avatar (Bigger, with a nice border and shadow) -->
                            <div class="sitter-avatar-img" style="width: 170px; height: 170px; border-radius: 50%; flex-shrink: 0; background-image: url('<%= request.getContextPath()%>/images/<%= user.getProfileImage()%>'); background-size: cover; background-position: center; border: 4px solid white; box-shadow: 0 4px 10px rgba(0,0,0,0.08);"></div>

                            <!-- The Caption (Forced to the left, right next to the picture) -->
                            <div style="text-align: left;">
                                <h1 style="font-size: 1.5rem; font-weight: 800; color: var(--text-main); margin-bottom: 0.25rem;">Welcome back, <%= user.getName()%>!</h1>
                                <p style="color: var(--text-muted); margin-bottom: 0;">Ready to find a pal for your pet?</p>
                            </div>

                        </div>

                        <!-- Filter Chips -->
                        <div class="flex-row wrap gap-1 mt-1">
                            <div class="filter-chip active">
                                <span class="material-symbols-outlined icon-sm">location_on</span> Near Me
                            </div>
                            <div class="filter-chip">
                                <span class="material-symbols-outlined icon-sm">attach_money</span> Under RM 50
                            </div>
                            <div class="filter-chip">
                                <span class="material-symbols-outlined icon-sm">pets</span> Dogs Only
                            </div>
                            <div class="filter-chip">
                                <span class="material-symbols-outlined icon-sm">filter_list</span> More Filters
                            </div>
                        </div>

                        <!-- Top Rated Sitters (DYNAMIC) -->
                        <div class="mt-2">
                            <div class="flex-row justify-between mb-2">
                                <h2 style="font-size: 1.25rem; font-weight: 700;">Top Recommended Sitters</h2>
                                <a href="<%= request.getContextPath()%>/SearchListings" style="color: var(--color-primary); font-weight: 700; font-size: 0.875rem;">View All</a>
                            </div>

                            <div class="grid-cards">
                                <%
                                    if (topSitters != null && !topSitters.isEmpty()) {
                                        int cardCount = 0; // Initialize a counter

                                        for (serviceListing sitter : topSitters) {
                                            if (cardCount >= 6) {
                                                break;
                                            }
                                            // 1. Cleanly grab the pre-calculated data from the model (No DB calls in the JSP!)
                                            double avgRating = sitter.getAverageRating();
                                            int reviewCount = sitter.getReviewCount();
                                            double distance = sitter.getDistance();
                                %>

                                <div class="sitter-card" style="position: relative;">
                                    <div class="card-img-header" style="background-image: url('<%= (sitter.getServiceImage() != null && !sitter.getServiceImage().isEmpty())
                                            ? request.getContextPath() + "/images/" + sitter.getServiceImage()
                                            : request.getContextPath() + "/assets/images/default_service.png"%>'); position: relative;">

                                        <% if (sitter.getMatchScore() > 80.0) { %>
                                        <div style="position: absolute; top: 12px; left: 12px; background: white; color: #eab308 ; padding: 4px 10px; border-radius: 20px; font-size: 0.75rem; font-weight: 800; display: flex; align-items: center; gap: 4px; box-shadow: 0 2px 4px rgba(0,0,0,0.2);">
                                            <span class="material-symbols-outlined" style="font-size: 14px;">diamond</span> Top Match
                                        </div>
                                        <% } %>

                                        <div class="rating-badge">
                                            <span class="material-symbols-outlined icon-sm" style="color: #eab308; font-variation-settings: 'FILL' 1;">star</span>
                                            <% if (reviewCount > 0) {%>
                                            <%= String.format("%.1f", avgRating)%> (<%= reviewCount%>)
                                            <% } else { %>
                                            New
                                            <% }%>
                                        </div>

                                    </div>
                                    <div class="card-padding">
                                        <div class="flex-row justify-between align-start">
                                            <div>
                                                <div class="flex-row gap-1">
                                                    <h3 style="font-weight: 700; font-size: 1.2rem;"><%= sitter.getServices().replaceAll("[\"\\[\\]]", "")%></h3>
                                                </div>
                                                <div class="flex-row gap-1">
                                                    <h3 style="font-weight: 700; font-size: 1rem;"><%= sitter.getSitterName()%></h3>
                                                    <span class="material-symbols-outlined" style="color: var(--color-primary); font-size: 18px;" title="Verified">verified</span>
                                                </div>

                                                <p class="text-xs text-muted">
                                                    <%= sitter.getCity()%> • 
                                                    <b style="color: var(--color-primary);"><%= String.format("%.1f", distance)%> km away</b>
                                                </p>
                                            </div>
                                            <div class="text-right">
                                                <p style="font-weight: 700; color: var(--color-primary); font-size: 1.125rem;">RM <%= String.format("%.0f", sitter.getPricePerDay())%></p>
                                                <p class="text-xs text-muted">per night</p>
                                            </div>
                                        </div>
                                        <div style="margin-top: 0.75rem; padding-top: 0.75rem; border-top: 1px solid var(--border-color);">
                                            <p style="font-size: 0.875rem; color: #4b5563; line-height: 1.4; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden;">
                                                <%= sitter.getBio()%>
                                            </p>
                                        </div>
                                        <div style="padding-top: 1.25rem;">
                                            <a href="<%= request.getContextPath()%>/ViewProfile?id=<%= sitter.getListingId()%>" class="btn btn-block" style="background-color: var(--color-primary); color: white; text-align: center; display: block; text-decoration: none; padding: 10px; border-radius: 8px; font-weight: 600;">
                                                View Full Profile
                                            </a>
                                        </div>
                                    </div>
                                </div>
                                <%
                                        cardCount++;
                                    } // End loop
                                } else {
                                %>
                                <div class="card card-padding text-center" style="grid-column: 1 / -1;">
                                    <p class="text-muted">No sitters available in your area at the moment.</p>
                                    <a href="<%= request.getContextPath()%>/manage_profile.jsp" class="btn btn-primary" style="margin-top: 10px; display: inline-block;">Update Your Address</a>
                                </div>
                                <% } %>
                            </div>
                        </div>

                    </div>

                    <!-- Right Column (Sidebar) -->
                    <div class="flex-col gap-3">

                        <!-- Upcoming Panel (DYNAMIC) -->
                        <div class="card card-padding">
                            <div class="flex-row justify-between mb-2">
                                <h3 style="font-size: 1.125rem; font-weight: 700;">Upcoming</h3>
                                <div style="background: rgba(14, 119, 108, 0.1); padding: 6px; border-radius: 8px; color: var(--color-primary);">
                                    <span class="material-symbols-outlined icon-sm">calendar_month</span>
                                </div>
                            </div>

                            <%
                                boolean foundUpcoming = false;
                                if (myBookings != null) {
                                    for (Booking b : myBookings) {
                                        // 1. UPDATED: Find the first booking that is active, including the new Handshake statuses!
                                        if ("Confirmed".equals(b.getStatus()) || "Pending".equals(b.getStatus()) || "Waiting for Payment".equals(b.getStatus()) || "Pending Handoff".equals(b.getStatus()) || "In Progress".equals(b.getStatus())) {
                                            foundUpcoming = true;

                                            // 2. UPDATED: Determine badge color for ALL active states
                                            String badgeStyle = "background-color: #dbeafe; color: #1e3a8a;"; // Default / Waiting
                                            if ("Confirmed".equals(b.getStatus())) {
                                                badgeStyle = "background-color: #dcfce7; color: #16a34a;";
                                            } else if ("Pending".equals(b.getStatus())) {
                                                badgeStyle = "background-color: #fef3c7; color: #b45309;";
                                            } else if ("Pending Handoff".equals(b.getStatus())) {
                                                badgeStyle = "background-color: #fef3c7; color: #d97706;";
                                            } else if ("In Progress".equals(b.getStatus())) {
                                                badgeStyle = "background-color: #eff6ff; color: #1d4ed8;";
                                            }
                            %>
                            <div class="timeline-item">
                                <div class="timeline-dot"></div>
                                <div class="flex-col gap-1">
                                    <div class="flex-row justify-between align-start">
                                        <div>
                                            <p class="text-xs font-bold text-muted" style="text-transform: uppercase;"><%= new java.text.SimpleDateFormat("MMM dd, h:mm a").format(b.getStartDate())%></p>
                                            <h4 class="font-bold">Booking #<%= b.getBookingId()%></h4>
                                            <p class="text-sm text-muted">with <%= b.getSitterName()%></p>
                                        </div>
                                        <span class="badge text-xs" style="<%= badgeStyle%> width: fit-content; padding: 0.2rem 0.5rem;"><%= b.getStatus()%></span>
                                    </div>

                                    <div style="background: var(--bg-body); padding: 0.75rem; border-radius: var(--radius-md); display: flex; gap: 0.75rem; align-items: center;">
                                        <div class="nav-avatar" style="background-color: var(--color-primary); color: white; display: flex; align-items: center; justify-content: center; font-weight: bold; font-size: 1.2rem; border:none;">
                                            <%= b.getSitterName().substring(0, 1).toUpperCase()%>
                                        </div>
                                        <div class="flex-col">
                                            <div class="flex-row gap-1 text-sm"><span class="material-symbols-outlined icon-sm">logout</span> Ends: <%= new java.text.SimpleDateFormat("MMM dd, h:mm a").format(b.getEndDate())%></div>
                                            <div class="flex-row gap-1 text-sm"><span class="material-symbols-outlined icon-sm">pets</span> For <%= b.getPetName()%></div>
                                        </div>
                                    </div>

                                    <div class="flex-col gap-2 mt-2">
                                        <% if ("Waiting for Payment".equals(b.getStatus())) {%>
                                        <form action="<%= request.getContextPath()%>/CheckoutServlet" method="POST" style="margin: 0;">
                                            <input type="hidden" name="bookingId" value="<%= b.getBookingId()%>">
                                            <button type="submit" class="btn btn-sm btn-block font-bold" style="background-color: var(--color-primary); color: white; padding: 0.5rem; border-radius: 6px;">Pay Now</button>
                                        </form>
                                        <% } else if ("Confirmed".equals(b.getStatus())) {
                                            boolean isReady = !new java.sql.Timestamp(System.currentTimeMillis()).before(b.getStartDate());
                                        %>
                                        <form action="<%= request.getContextPath()%>/Handshake" method="POST" style="margin: 0;">
                                            <input type="hidden" name="bookingId" value="<%= b.getBookingId()%>">
                                            <button type="submit" class="btn btn-sm btn-block font-bold" 
                                                    style="background-color: <%= isReady ? "var(--color-primary)" : "#94a3b8"%>; color: white; padding: 0.5rem; border: none; border-radius: 6px; cursor: <%= isReady ? "pointer" : "not-allowed"%>;" 
                                                    <%= isReady ? "" : "disabled"%>>
                                                <span class="material-symbols-outlined" style="font-size: 14px; vertical-align: middle;"><%= isReady ? "front_hand" : "lock_clock"%></span> 
                                                <%= isReady ? "Dropped Off Pet" : "Available " + b.getStartDate().toString().substring(0, 10)%>
                                            </button>
                                        </form>
                                        <% } else if ("Pending Handoff".equals(b.getStatus())) { %>
                                        <div class="text-center text-xs font-bold" style="padding: 0.5rem; background: #f8fafc; border-radius: 6px; border: 1px dashed #cbd5e1; color: #64748b;">
                                            Waiting for Sitter...
                                        </div>
                                        <% } else if ("In Progress".equals(b.getStatus())) { %>
                                        <div class="text-center text-xs font-bold" style="padding: 0.5rem; background-color: #eff6ff; color: #1d4ed8; border-radius: 6px; border: 1px solid #bfdbfe;">
                                            <span class="material-symbols-outlined" style="font-size: 14px; vertical-align: middle;">sync</span> In Progress
                                        </div>
                                        <% }%>

                                        <a href="<%= request.getContextPath()%>/BookingServlet" class="btn btn-outline btn-sm btn-block" style="text-align: center; text-decoration: none; padding: 0.5rem; border-radius: 6px;">View Details</a>
                                    </div>
                                </div>
                            </div>
                            <%
                                            break; // Only show the most immediate upcoming booking in the sidebar
                                        }
                                    }
                                }

                                if (!foundUpcoming) {
                            %>
                            <div class="text-center py-3">
                                <span class="material-symbols-outlined text-muted" style="font-size: 2rem;">event_busy</span>
                                <p class="text-sm text-muted mt-1 font-bold">No upcoming bookings.</p>
                            </div>
                            <% }%>

                            <div class="text-center" style="margin-top: 1rem; border-top: 1px solid var(--border-color); padding-top: 1rem;">
                                <a href="<%= request.getContextPath()%>/BookingServlet" class="text-sm font-bold" style="color: var(--color-primary); display: inline-flex; align-items: center; gap: 4px; text-decoration: none;">
                                    View all bookings <span class="material-symbols-outlined icon-sm">arrow_forward</span>
                                </a>
                            </div>
                        </div>

                        <!-- Promo Card -->
                        <div class="promo-card">
                            <div class="promo-icon-bg">
                                <span class="material-symbols-outlined icon-xl">verified_user</span>
                            </div>
                            <div style="position: relative; z-index: 10;">
                                <h3 class="font-bold" style="font-size: 1.25rem; margin-bottom: 0.5rem;">Safe &amp; Secure</h3>
                                <p style="font-size: 0.875rem; opacity: 0.9; margin-bottom: 1rem;">Every booking on PawStay is covered by our Premium Insurance and 24/7 Support.</p>
                                <button class="btn btn-sm" style="background: white; color: var(--color-primary);">
                                    Learn More
                                </button>
                            </div>
                        </div>

                    </div>
                </div>

                <!-- Booking success message box -->
                <div id="successModal" style="display: none; position: fixed; top: 0; left: 0; width: 100vw; height: 100vh; background-color: rgba(0, 0, 0, 0.4); z-index: 9999; justify-content: center; align-items: center; backdrop-filter: blur(2px);">
                    <div style="background-color: var(--bg-body, #fff); padding: 2.5rem 2rem; border-radius: 16px; max-width: 400px; width: 90%; text-align: center; box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.1), 0 10px 10px -5px rgba(0, 0, 0, 0.04); animation: slideUp 0.3s ease-out;">

                        <div style="width: 80px; height: 80px; border-radius: 50%; background-color: #dcfce7; color: #16a34a; display: flex; justify-content: center; align-items: center; margin: 0 auto 1.5rem auto;">
                            <span class="material-symbols-outlined" style="font-size: 40px;">check_circle</span>
                        </div>

                        <h2 style="font-weight: 800; font-size: 1.5rem; margin-bottom: 0.5rem; color: var(--text-main);">Booking Requested!</h2>
                        <p style="color: var(--text-muted); font-size: 0.95rem; line-height: 1.5; margin-bottom: 2rem;">
                            Your request has been successfully sent to the Pet Sitter. You will receive a notification as soon as they respond.
                        </p>

                        <button id="closeModalBtn" style="background-color: var(--color-primary); color: white; width: 100%; padding: 0.85rem; border: none; border-radius: 8px; font-weight: bold; font-size: 1rem; cursor: pointer; transition: opacity 0.2s;">
                            Got it, thanks!
                        </button>
                    </div>
                </div>
            </main>
        </div>

        <script>
            document.addEventListener('DOMContentLoaded', function () {
                const urlParams = new URLSearchParams(window.location.search);

                if (urlParams.get('msg') === 'booking_sent') {
                    const modal = document.getElementById('successModal');
                    const closeBtn = document.getElementById('closeModalBtn');

                    if (modal)
                        modal.style.display = 'flex';
                    if (closeBtn) {
                        closeBtn.addEventListener('click', function () {
                            modal.style.display = 'none';
                        });
                    }
                    window.history.replaceState({}, document.title, window.location.pathname);
                }
            });
        </script>

        <!-- Include Footer -->
        <jsp:include page="/footer.jsp" />                        
    </body>
</html>