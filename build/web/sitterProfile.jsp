<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User" %>
<%@ page import="model.serviceListing" %>
<%@ page import="model.Review" %>
<%@ page import="dao.ReviewDAO" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.SimpleDateFormat" %>

<%
    User user = (User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    serviceListing profile = (serviceListing) request.getAttribute("profile");
    if (profile == null) {
        response.sendRedirect(request.getContextPath() + "/SearchListings");
        return;
    }

    // Fetch the reviews for this specific sitter profile
    ReviewDAO reviewDAO = new ReviewDAO();
    List<Review> reviews = reviewDAO.getPublicReviewsForSitter(profile.getSitterId());

    double avgRating = 0.0;
    int reviewCount = (reviews != null) ? reviews.size() : 0;

    if (reviewCount > 0) {
        double totalStars = 0;
        for (Review r : reviews) {
            totalStars += r.getRating();
        }
        avgRating = totalStars / reviewCount;
    }

    // Clean JSON string
    String rawServices = profile.getServices();
    String cleanServices = rawServices != null ? rawServices.replaceAll("[\\[\\]\"]", "").replace(",", ", ") : "None";

    dao.BookingDAO dateDAO = new dao.BookingDAO();
    List<String> redDates = dateDAO.getDynamicBlockedDates(profile.getSitterId(), cleanServices);

    StringBuilder jsDisabledDates = new StringBuilder("[");
    for (int i = 0; i < redDates.size(); i++) {
        jsDisabledDates.append("'").append(redDates.get(i)).append("'");
        if (i < redDates.size() - 1) {
            jsDisabledDates.append(", ");
        }
    }
    jsDisabledDates.append("]");
%>
<!DOCTYPE html>
<html class="light" lang="en">
    <head>
        <meta charset="utf-8"/>
        <meta content="width=device-width, initial-scale=1.0" name="viewport"/>
        <title><%= profile.getSitterName()%>'s Profile - PawStay</title>
        <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;700;800&display=swap" rel="stylesheet"/>
        <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&display=swap" rel="stylesheet"/>
        <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">

        <!--//Flatpickr calendar design-->
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/flatpickr.min.css">
        <script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>
        
        <!--Maps UI-->
        <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css" />
        <script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>
    </head>
    <body>
        <div class="page-wrapper">
            <jsp:include page="navbar.jsp" />

            <main class="container main-content" style="margin-top: 3rem;
                  margin-bottom: 4rem;">

                <div class="mb-4">
                    <a href="<%= request.getContextPath() %>/SearchListings" class="flex-row align-center gap-1 text-muted" style="text-decoration: none;
                       font-weight: 500;">
                        <span class="material-symbols-outlined icon-sm">arrow_back</span> Back to Search
                    </a>
                </div>

                <div class="profile-layout">
                    <div class="flex-col gap-4">

                        <div class="flex-row gap-4 align-center">
                            <div class="sitter-avatar-img" style="background-image: url('<%= request.getContextPath()%>/images/<%= profile.getProfileImage()%>');
                                 margin-right:30px;"></div>
                            <div>
                                <h1 class="font-bold" style="font-size: 2.5rem;
                                    margin-bottom: 0.25rem;"><%= profile.getSitterName()%></h1>
                                <form action="<%= request.getContextPath()%>/ViewProfile" method="POST" style="margin: 0;">
                                    <input type="hidden" name="id" value="<%= profile.getListingId()%>">
                                    <input type="hidden" name="action" value="portfolio">

                                    <button type="submit" class="btn btn-outline" style="display: inline-flex;
                                            align-items: center;
                                            gap: 8px;
                                            cursor: pointer;
                                            border-radius: 6px;
                                            padding: 0.5rem 1rem;
                                            background: transparent;
                                            font-family: inherit;">
                                        <span class="material-symbols-outlined icon-sm">analytics</span>
                                        View Sitter Portfolio
                                    </button>
                                </form>
                                <div class="flex-row gap-2 align-center">
                                    <span class="badge badge-success flex-row align-center gap-1" style="padding: 0.3rem 0.6rem;">

                                        <span class="material-symbols-outlined icon-sm">verified</span> Verified Sitter
                                    </span>
                                    <span class="text-muted text-sm font-bold">Listing <%= profile.getListingId()%></span>
                                </div>
                            </div>
                        </div>

                        <div class="card card-padding mt-2">
                            <h3 class="font-bold text-lg mb-3">Services Offered</h3>
                            <div style="display: flex;
                                 flex-wrap: wrap;
                                 gap: 0.75rem;">
                                <span style="background-color: var(--bg-body);
                                      border: 1px solid var(--color-primary);
                                      color: var(--color-primary);
                                      padding: 0.5rem 1rem;
                                      border-radius: 8px;
                                      font-weight: 700;">
                                    <%= cleanServices%>
                                </span>
                            </div>
                        </div>

                        <div class="card card-padding">
                            <h3 class="font-bold text-lg mb-3">About <%= profile.getSitterName()%></h3>
                            <p class="text-body" style="line-height: 1.8;
                               white-space: pre-wrap;"><%= profile.getBio()%></p>
                        </div>

                        <!--Map Container-->
                        <div class="profile-section map-container" style="margin: 2rem 0;">
                            <h3 class="section-title" style="margin-bottom: 1rem;">Location</h3>
                            <div id="profileMap" style="height: 350px;
                                 width: 100%;
                                 border-radius: 12px;
                                 border: 1px solid var(--border-color);
                                 z-index: 1;"></div>

                            <p class="text-xs text-muted" style="margin-top: 8px;">
                                <span class="material-symbols-outlined icon-xs" style="vertical-align: middle;">location_on</span>
                                Located in ${profile.city != null ? profile.city : "their registered area"}
                            </p>
                        </div>


                        <!-- Review Container -->
                        <div class="reviews-section mt-5" style="margin-top: 3rem;
                             border-top: 1px solid var(--border-color);
                             padding-top: 2rem;">

                            <!-- Section Header & Overall Average -->
                            <div class="flex-row justify-between align-center" style="margin-bottom: 1.5rem;">
                                <h2 style="font-size: 1.5rem;
                                    font-weight: 800;
                                    color: var(--text-main);
                                    margin: 0;">Ratings & Reviews</h2>
                                <div class="flex-row align-center gap-1">
                                    <span class="material-symbols-outlined icon-md" style="color: #eab308;
                                          font-variation-settings: 'FILL' 1;">star</span>
                                    <span style="font-weight: 800;
                                          font-size: 1.25rem;
                                          color: var(--text-main);"><%= reviewCount > 0 ? String.format("%.1f", avgRating) : "New"%></span>
                                    <span class="text-muted" style="font-size: 0.9rem;">(<%= reviewCount%> reviews)</span>
                                </div>
                            </div>

                            <!-- Review Cards -->
                            <div class="reviews-list flex-col gap-3">

                                <% if (reviewCount == 0) { %>
                                <!-- Empty State -->
                                <div class="text-center" style="padding: 3rem 1rem;
                                     background: rgba(0,0,0,0.02);
                                     border-radius: 12px;
                                     border: 1px dashed var(--border-color);">
                                    <span class="material-symbols-outlined icon-lg text-muted" style="font-size: 2.5rem;">forum</span>
                                    <p class="text-muted mt-2 font-bold">No reviews yet.</p>
                                    <p class="text-xs text-muted">Be the first to leave a review after booking!</p>
                                </div>

                                <% } else {
                                    // Date formatter for your Timestamp
                                    SimpleDateFormat sdf = new SimpleDateFormat("MMM dd, yyyy");

                                    // Loop through each review and print a card
                                    for (Review r : reviews) {
                                %>
                                <!-- Individual Review Card -->
                                <div class="review-card" style="padding: 1.5rem;
                                     border: 1px solid var(--border-color);
                                     border-radius: 12px;
                                     background: var(--bg-body);">

                                    <div class="flex-row justify-between align-start" style="margin-bottom: 1rem;">

                                        <!-- Reviewer Info -->
                                        <div class="flex-row gap-3 align-center">
                                            <!-- Initial Avatar Circle using AuthorName -->
                                            <div style="width: 42px;
                                                 height: 42px;
                                                 border-radius: 50%;
                                                 background-color: var(--color-primary);
                                                 color: white;
                                                 display: flex;
                                                 align-items: center;
                                                 justify-content: center;
                                                 font-weight: bold;
                                                 font-size: 1.1rem;">
                                                <%= r.getAuthorName() != null && !r.getAuthorName().isEmpty() ? r.getAuthorName().substring(0, 1).toUpperCase() : "U"%>
                                            </div>
                                            <div>
                                                <h4 style="font-weight: 700;
                                                    margin: 0;
                                                    font-size: 1rem;"><%= r.getAuthorName() != null ? r.getAuthorName() : "PawStay User"%></h4>
                                                <p class="text-xs text-muted" style="margin: 0;
                                                   margin-top: 2px;"><%= r.getCreatedAt() != null ? sdf.format(r.getCreatedAt()) : "Recent"%></p>
                                            </div>
                                        </div>

                                        <!-- Star Row -->
                                        <div class="flex-row gap-1">
                                            <% for (int i = 1; i <= 5; i++) {%>
                                            <span class="material-symbols-outlined" style="font-size: 18px;
                                                  color: <%= i <= r.getRating() ? "#eab308" : "#d1d5db"%>;
                                                  font-variation-settings: 'FILL' <%= i <= r.getRating() ? "1" : "0"%>;">star</span>
                                            <% }%>
                                        </div>

                                    </div>

                                    <!-- Review Text -->
                                    <p style="color: #4b5563;
                                       line-height: 1.6;
                                       margin: 0;
                                       font-size: 0.95rem;">
                                        "<%= r.getText() != null ? r.getText() : "No written feedback provided."%>"
                                    </p>

                                </div>
                                <%  } // End Loop
                                    }%>

                            </div>
                        </div>
                    </div>


                    <!--//Right side Booking Widget Block-->
                    <div class="card card-padding" style=" border: 2px solid var(--color-primary);">
                        <div class="text-center mb-4">
                            <span class="block font-bold" style="font-size: 2.5rem;
                                  color: var(--color-primary);">RM <%= String.format("%.2f", profile.getPricePerDay())%></span>
                            <span class="text-muted font-bold text-sm" style="text-transform: uppercase;"></span>
                        </div>
                        <hr style="border: 0;
                            border-top: 1px solid var(--border-color);
                            margin-bottom: 1.5rem;">

                        <%
                            // Fetch error and previous inputs from session
                            String errorMsg = (String) session.getAttribute("bookingError");
                            String prevPetId = (String) session.getAttribute("bookingPetId");
                            String prevStart = (String) session.getAttribute("bookingStartDate");
                            String prevEnd = (String) session.getAttribute("bookingEndDate");

                            if (errorMsg != null) {
                                session.removeAttribute("bookingError");
                                session.removeAttribute("bookingPetId");
                                session.removeAttribute("bookingServiceName");
                                session.removeAttribute("bookingStartDate");
                                session.removeAttribute("bookingEndDate");
                        %>
                        <div style="background-color: #fee2e2;
                             color: #b91c1c;
                             padding: 0.75rem;
                             border-radius: 8px;
                             margin-bottom: 1rem;
                             font-size: 0.85rem;
                             font-weight: bold;
                             text-align: center;">
                            <%= errorMsg%>
                        </div>
                        <% } else {
                                prevPetId = "";
                                prevStart = "";
                                prevEnd = "";
                            }
                        %>

                        <form action="<%= request.getContextPath() %>/BookingServlet" method="POST" id="bookingForm" class="flex-col gap-3">
                            <input type="hidden" name="listingId" value="<%= profile.getListingId()%>">
                            <input type="hidden" name="sitterId" value="<%= profile.getSitterId()%>">
                            <input type="hidden" id="pricePerDay" value="<%= profile.getPricePerDay()%>">

                            <input type="hidden" name="startDate" id="submitStartDate" value="<%= prevStart%>">
                            <input type="hidden" name="endDate" id="submitEndDate" value="<%= prevEnd%>">

                            <input type="hidden" name="serviceName" id="lockedService" value="<%= cleanServices%>">


                            <div style="background-color: #f8fafc;
                                 border: 1px solid var(--border-color);
                                 padding: 0.75rem;
                                 border-radius: 8px;
                                 text-align: center;
                                 margin-bottom: 0.5rem;">
                                <span class="text-sm text-muted">Booking for:</span>
                                <span class="font-bold" style="color: var(--color-primary);
                                      margin-left: 5px;"><%= cleanServices%></span>
                            </div>

                            <div class="form-group">
                                <label class="font-bold text-sm">Select Pet</label>
                                <select name="petId" class="form-control" required style="width: 100%;
                                        padding: 0.75rem;
                                        border-radius: 8px;
                                        border: 1px solid var(--border-color);">
                                    <option value="">-- Choose your pet --</option>
                                    <%
                                        java.util.List<model.Pet> myPets = (java.util.List<model.Pet>) request.getAttribute("myPets");
                                        if (myPets != null) {
                                            for (model.Pet p : myPets) {
                                                String isSelected = String.valueOf(p.getPetId()).equals(prevPetId) ? "selected" : "";
                                    %>
                                    <option value="<%= p.getPetId()%>" <%= isSelected%>><%= p.getName()%> (<%= p.getBreed()%>)</option>
                                    <%      }
                                        }%>
                                </select>
                            </div>

                            <div style="display: grid;
                                 grid-template-columns: 1fr 1fr;
                                 gap: 1rem;">
                                <div class="form-group">
                                    <label id="startLabel" class="font-bold text-sm">Drop-off</label>
                                    <input type="date" id="uiStartDate" required style="width: 100%;
                                           padding: 0.75rem;
                                           border-radius: 8px;
                                           border: 1px solid var(--border-color);">
                                </div><br>
                                <div class="form-group" id="endWrapper">
                                    <label id="endLabel" class="font-bold text-sm">Pick-up</label>
                                    <input type="date" id="uiEndDate" required style="width: 100%;
                                           padding: 0.75rem;
                                           border-radius: 8px;
                                           border: 1px solid var(--border-color);">
                                </div>
                            </div>

                            <p id="timeHelperText" class="text-xs" style="margin-top: -0.5rem;
                               color: var(--color-primary);
                               font-weight: bold;"></p>

                            <div id="priceCalculator" style="display: none;
                                 background-color: var(--bg-body);
                                 padding: 1rem;
                                 border-radius: 8px;
                                 border: 1px solid var(--border-color);
                                 margin-top: 0.5rem;">
                                <div class="flex-row justify-between mb-2">
                                    <span class="text-sm text-muted" id="calcBreakdown"></span>
                                    <span class="font-bold text-sm">RM <span id="subtotalDisplay">0.00</span></span>
                                </div>
                                <hr style="border: 0;
                                    border-top: 1px dashed var(--border-color);
                                    margin: 0.5rem 0;">
                                <div class="flex-row justify-between">
                                    <span class="font-bold">Total</span>
                                    <span class="font-bold" style="color: var(--color-primary);
                                          font-size: 1.2rem;">RM <span id="totalPriceDisplay">0.00</span></span>
                                </div>
                            </div>

                            <button type="submit" class="btn btn-block mt-3" style="background-color: var(--color-primary);
                                    color: white;
                                    padding: 1.2rem;
                                    font-size: 1.1rem;
                                    border: none;
                                    border-radius: 8px;
                                    cursor: pointer;">
                                Request to Book
                            </button>
                        </form>
                        <p class="text-center text-xs text-muted mt-3">You won't be charged yet.</p>
                    </div>
                </div>
            </main>
            <div id="errorModal" style="display: none;
                 position: fixed;
                 top: 0;
                 left: 0;
                 width: 100vw;
                 height: 100vh;
                 background-color: rgba(0, 0, 0, 0.4);
                 z-index: 9999;
                 justify-content: center;
                 align-items: center;
                 backdrop-filter: blur(2px);">
                <div style="background-color: var(--bg-body, #fff);
                     padding: 2.5rem 2rem;
                     border-radius: 16px;
                     max-width: 400px;
                     width: 90%;
                     text-align: center;
                     box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.1), 0 10px 10px -5px rgba(0, 0, 0, 0.04);
                     animation: slideUp 0.3s ease-out;">

                    <div style="width: 80px;
                         height: 80px;
                         border-radius: 50%;
                         background-color: #fee2e2;
                         color: #dc2626;
                         display: flex;
                         justify-content: center;
                         align-items: center;
                         margin: 0 auto 1.5rem auto;">
                        <span class="material-symbols-outlined" style="font-size: 40px;">error</span>
                    </div>

                    <h2 style="font-weight: 800;
                        font-size: 1.5rem;
                        margin-bottom: 0.5rem;
                        color: var(--text-main);">Wait a minute...</h2>
                    <p id="errorModalText" style="color: var(--text-muted);
                       font-size: 0.95rem;
                       line-height: 1.5;
                       margin-bottom: 2rem;">
                    </p>

                    <button id="closeErrorModalBtn" style="background-color: #dc2626;
                            color: white;
                            width: 100%;
                            padding: 0.85rem;
                            border: none;
                            border-radius: 8px;
                            font-weight: bold;
                            font-size: 1rem;
                            cursor: pointer;
                            transition: opacity 0.2s;">
                        Understood
                    </button>
                </div>
            </div>
        </div>
        <jsp:include page="footer.jsp" />
        <script>
            document.addEventListener('DOMContentLoaded', function () {

                // ==========================================
                // 0. YOUR CUSTOM MODAL INTEGRATION
                // ==========================================
                function showUserError(message) {
                    const modal = document.getElementById('errorModal');
                    const textElement = document.getElementById('errorModalText');

                    if (modal && textElement) {
                        textElement.innerText = message;
                        modal.style.display = 'flex';
                    } else {
                        alert(message);
                    }
                }

                document.getElementById('closeErrorModalBtn')?.addEventListener('click', function () {
                    document.getElementById('errorModal').style.display = 'none';
                });

                // ==========================================
                // 1. DYNAMIC BOOKING & RULES ENGINE
                // ==========================================
                const lockedServiceInput = document.getElementById('lockedService');
                const uiStartDate = document.getElementById('uiStartDate');
                const uiEndDate = document.getElementById('uiEndDate');
                const endWrapper = document.getElementById('endWrapper');
                const timeHelperText = document.getElementById('timeHelperText');
                const startLabel = document.getElementById('startLabel');
                const endLabel = document.getElementById('endLabel');

                const submitStartDate = document.getElementById('submitStartDate');
                const submitEndDate = document.getElementById('submitEndDate');
                const priceCalculator = document.getElementById('priceCalculator');
                const calcBreakdown = document.getElementById('calcBreakdown');

                const priceElement = document.getElementById('pricePerDay');
                const pricePerDay = priceElement ? parseFloat(priceElement.value) : 0;

                const now = new Date();
                now.setMinutes(now.getMinutes() - now.getTimezoneOffset());
                const minDateTime = now.toISOString().slice(0, 16);
                const minDateOnly = minDateTime.split('T')[0];

                // --- 1. Morph the UI ---
                function initializeFormMode() {
                    if (!lockedServiceInput)
                        return;
                    const service = lockedServiceInput.value.trim();
                    uiEndDate.required = true;

                    if (service === 'Boarding') {
                        uiStartDate.type = 'text'; // Flatpickr handles this now
                        uiEndDate.type = 'text';
                        endWrapper.style.display = 'block';
                        startLabel.innerText = "Check-in Date";
                        endLabel.innerText = "Check-out Date";
                        timeHelperText.innerText = "Rigid Times: Check-in at 2:00 PM, Check-out at 12:00 PM";

                    } else if (service === 'Pet Daycare') {
                        uiStartDate.type = 'text';
                        endWrapper.style.display = 'none';
                        uiEndDate.required = false;
                        startLabel.innerText = "Daycare Date";
                        timeHelperText.innerText = "Standard Times: Drop-off at 8:00 AM, Pick-up at 6:00 PM";

                    } else if (service === 'Grooming' || service === 'Dog Walking') {
                        uiStartDate.type = 'text';
                        endWrapper.style.display = 'none';
                        uiEndDate.required = false;
                        startLabel.innerText = "Session Start Time";
                        timeHelperText.innerText = "Available 8:00 AM - 5:00 PM. Duration: 1 Hour.";

                    } else {
                        // House Sitting
                        uiStartDate.type = 'text';
                        uiEndDate.type = 'text';
                        endWrapper.style.display = 'block';
                        startLabel.innerText = "Start Time";
                        endLabel.innerText = "End Time";
                        timeHelperText.innerText = "Hourly or Multi-day flexibility";
                    }
                }

                // --- 2. Calculate Final Times and Price ---
                function calculateDatesAndPrice() {
                    const service = lockedServiceInput.value.trim();
                    if (!service || !uiStartDate.value)
                        return;

                    let startValueStr = uiStartDate.value;
                    let finalStart = '';
                    let finalEnd = '';
                    let startObj = null;
                    let endObj = null;

                    if (service === 'Boarding') {
                        if (!uiEndDate.value)
                            return;
                        finalStart = startValueStr + "T14:00";
                        finalEnd = uiEndDate.value + "T12:00";
                        startObj = new Date(finalStart);
                        endObj = new Date(finalEnd);

                    } else if (service === 'Pet Daycare') {
                        finalStart = startValueStr + "T08:00";
                        finalEnd = startValueStr + "T18:00";
                        startObj = new Date(finalStart);
                        endObj = new Date(finalEnd);

                    } else if (service === 'Grooming' || service === 'Dog Walking') {
                        finalStart = startValueStr;
                        startObj = new Date(finalStart);
                        endObj = new Date(startObj.getTime() + (60 * 60 * 1000));

                        const offset = endObj.getTimezoneOffset() * 60000;
                        finalEnd = (new Date(endObj - offset)).toISOString().slice(0, 16);

                        const hour = startObj.getHours();
                        if (hour < 8 || hour >= 17) {
                            showUserError("This service can only be booked during working hours (8:00 AM - 5:00 PM).");
                            uiStartDate.value = '';
                            if (priceCalculator)
                                priceCalculator.style.display = 'none';
                            return;
                        }

                    } else {
                        // House Sitting
                        if (!uiEndDate.value)
                            return;
                        finalStart = startValueStr;
                        finalEnd = uiEndDate.value;
                        startObj = new Date(finalStart);
                        endObj = new Date(finalEnd);
                    }

                    if (endObj <= startObj) {
                        uiEndDate.value = '';
                        if (priceCalculator)
                            priceCalculator.style.display = 'none';
                        showUserError("The end time must be after the start time.");
                        return;
                    }

                    submitStartDate.value = finalStart;
                    submitEndDate.value = finalEnd;

                    // --- SECURE MATH ENGINE ---
                    let total = 0;
                    let breakdownText = "";

                    if (service === 'House Sitting') {
                        let minHours = 1;
                        let extraRate = 0;

                        try {
                            // 1. Direct JSP-to-JS Injection! Bypasses HTML entirely.
                            // Tomcat will print your database string right here as native JavaScript code.
                            const detailsObj = <%= (profile.getServiceDetails() != null && !profile.getServiceDetails().isEmpty()) ? profile.getServiceDetails() : "{}"%>;

                            // Debug log so you can see it in your browser console (F12)
                            console.log("Loaded DB Rules: ", detailsObj);

                            // 2. Safely parse the strings into math numbers
                            minHours = parseInt(detailsObj.minHours) || 1;

                            // 3. MAKE SURE THIS MATCHES YOUR DB EXACTLY!
                            // If your DB key is "extraHourly", change it here.
                            extraRate = parseFloat(detailsObj.extraHourlyRate) || 0;

                        } catch (e) {
                            console.error("Failed to read House Sitting rules:", e);
                        }

                        // 4. Calculate exact hour difference
                        let diffHours = Math.ceil(Math.abs(endObj - startObj) / (1000 * 60 * 60));
                        if (diffHours < 1)
                            diffHours = 1;

                        // 5. Apply the Pricing Rules
                        if (diffHours <= minHours) {
                            total = pricePerDay;
                            breakdownText = "Base Rate (" + diffHours + " hr" + (diffHours > 1 ? 's' : '') + " covered)";
                        } else {
                            let extra = diffHours - minHours;
                            total = pricePerDay + (extra * extraRate);
                            breakdownText = "Base Rate + (" + extra + " extra hr" + (extra > 1 ? 's' : '') + " @ RM " + extraRate.toFixed(2) + ")";
                        }

                    } else if (service === 'Grooming' || service === 'Dog Walking') {
                        total = pricePerDay;
                        breakdownText = "1 Session";

                    } else {
                        // Boarding & Daycare
                        let diffDays = Math.ceil(Math.abs(endObj - startObj) / (1000 * 60 * 60 * 24));
                        if (diffDays === 0)
                            diffDays = 1;
                        if (service === 'Pet Daycare')
                            diffDays = 1;

                        total = diffDays * pricePerDay;
                        let label = service === 'Pet Daycare' ? " day" : " nights";
                        breakdownText = "RM " + pricePerDay.toFixed(2) + " x " + diffDays + label;
                    }

                    calcBreakdown.textContent = breakdownText;
                    document.getElementById('subtotalDisplay').textContent = total.toFixed(2);
                    document.getElementById('totalPriceDisplay').textContent = total.toFixed(2);
                    if (priceCalculator)
                        priceCalculator.style.display = 'block';
                }

                // Run immediately on page load to setup labels
                initializeFormMode();

                // ==========================================
                // 3. FLATPICKR INITIALIZATION
                // ==========================================
                const unavailableDates = <%= jsDisabledDates != null ? jsDisabledDates.toString() : "[]"%>;
                const service = lockedServiceInput ? lockedServiceInput.value.trim() : '';
                const needsTime = (service === 'House Sitting' || service === 'Grooming' || service === 'Dog Walking');

                if (uiStartDate) {
                    window.startPickerInstance = flatpickr(uiStartDate, {
                        enableTime: needsTime,
                        dateFormat: needsTime ? "Y-m-d\\TH:i" : "Y-m-d",
                        minDate: "today",
                        disable: unavailableDates,
                        // --- NEW: Inject CSS for Booked Dates ---
                        onDayCreate: function (dObj, dStr, fp, dayElem) {
                            const localDate = fp.formatDate(dayElem.dateObj, "Y-m-d");
                            if (unavailableDates.includes(localDate)) {
                                dayElem.classList.add("booked-date");
                            }
                        },
                        onChange: function (selectedDates, dateStr, instance) {
                            if (window.endPickerInstance) {
                                window.endPickerInstance.set("minDate", dateStr);
                            }
                            calculateDatesAndPrice(); // Triggers the math!
                        }
                    });
                }

                if (uiEndDate) {
                    window.endPickerInstance = flatpickr(uiEndDate, {
                        enableTime: (service === 'House Sitting'),
                        dateFormat: (service === 'House Sitting') ? "Y-m-d\\TH:i" : "Y-m-d",
                        minDate: "today",
                        disable: unavailableDates,
                        // --- NEW: Inject CSS for Booked Dates ---
                        onDayCreate: function (dObj, dStr, fp, dayElem) {
                            const localDate = fp.formatDate(dayElem.dateObj, "Y-m-d");
                            if (unavailableDates.includes(localDate)) {
                                dayElem.classList.add("booked-date");
                            }
                        },
                        onChange: function () {
                            calculateDatesAndPrice(); // Triggers the math!
                        }
                    });
                }

                // ==========================================
                // 4. LEAFLET MAP INITIALIZATION LOGIC
                // ==========================================
                const mapContainer = document.getElementById('profileMap');
                if (mapContainer) {
                    var lat = parseFloat("${profile.latitude}");
                    var lng = parseFloat("${profile.longitude}");

                    if (!isNaN(lat) && !isNaN(lng) && lat !== 0.0 && lng !== 0.0) {
                        var map = L.map('profileMap').setView([lat, lng], 14);
                        L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
                            maxZoom: 19,
                            attribution: '© OpenStreetMap contributors'
                        }).addTo(map);

                        var circle = L.circle([lat, lng], {
                            color: '#059669',
                            fillColor: '#10b981',
                            fillOpacity: 0.25,
                            radius: 800
                        }).addTo(map);
                        circle.bindPopup("<b>Service Area</b><br>Exact address provided upon booking confirmation.").openPopup();
                    } else {
                        mapContainer.innerHTML = "<div style='display:flex; flex-direction:column; align-items:center; justify-content:center; height:100%; background:#f8fafc; color:#64748b; border-radius:12px;'><span class='material-symbols-outlined icon-md' style='margin-bottom:8px;'>location_off</span><span>Location data unavailable for this sitter.</span></div>";
                    }
                }
            });
        </script>
    </body>
</html>