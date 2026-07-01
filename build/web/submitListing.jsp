<%@page import="dao.UserDAO"%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.HashSet" %>
<%@ page import="java.util.Set" %>
<%@ page import="dao.serviceListingDAO" %>
<%@ page import="model.serviceListing" %>
<%
    // 1. Session Check
    User user = (User) session.getAttribute("user");
    if (user == null || !"SITTER".equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    // 2. UNIFIED SECURITY GATEKEEPER
    UserDAO userDAO = new UserDAO();
    String status = userDAO.getApplicationStatus(user.getUserId());

    // If they are not fully approved, kick them to the ViewListings page
    // where the beautiful Pending/Rejected lock screens will handle them.
    if (!"APPROVED".equalsIgnoreCase(status)) {
        response.sendRedirect(request.getContextPath() + "/ViewListings.jsp");
        return;
    }

    // 3. Fetch ALL of the Sitter's listings
    serviceListingDAO listingDAO = new serviceListingDAO();
    List<serviceListing> myListings = listingDAO.getAllListingsBySitterId(user.getUserId());

    // 4. GATEKEEPER: Find out what services they already offer
    Set<String> existingServices = new HashSet<>();
    if (myListings != null) {
        for (serviceListing listing : myListings) {
            String sName = listing.getServices();
            if (sName != null) {
                // Clean the string just in case there's old JSON data floating around
                existingServices.add(sName.replaceAll("[\\[\\]\"]", "").trim());
            }
        }
    }
%>
<!DOCTYPE html>
<html class="light" lang="en">
    <head>
        <meta charset="utf-8"/>
        <meta content="width=device-width, initial-scale=1.0" name="viewport"/>
        <title>Manage Service Listings - PawStay</title>

        <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;700;800&family=Noto+Sans:wght@400;500;700&display=swap" rel="stylesheet"/>
        <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&display=swap" rel="stylesheet"/>

        <link rel="stylesheet" href="<%= request.getContextPath()%>/style.css">

        <style>
            .listing-split-layout {
                display: grid;
                grid-template-columns: 6fr 4fr;
                gap: 2rem;
                align-items: start;
            }
            @media (max-width: 900px) {
                .listing-split-layout {
                    grid-template-columns: 1fr;
                }
            }
            .form-control {
                width: 100%;
                padding: 0.875rem;
                border: 1px solid var(--border-color, #e2e8f0);
                border-radius: 8px;
                font-family: inherit;
                background-color: var(--bg-body, #ffffff);
                margin-top: 0.5rem;
            }
            .form-control:focus {
                outline: none;
                border-color: var(--color-primary, #3b82f6);
            }
            .checkbox-label {
                cursor: pointer;
                padding: 0.5rem 0;
                border-bottom: 1px solid var(--border-color, #f1f5f9);
            }
            .checkbox-label:last-child {
                border-bottom: none;
            }
        </style>
    </head>
    <body>
        <div class="page-wrapper">
            <jsp:include page="navbar.jsp" />

            <main class="container main-content" style="margin-top: 2rem; margin-bottom: 2rem;">
                <div class="card card-padding">
                    <div class="flex-row justify-between mb-2 align-center">
                        <h3 class="font-bold text-lg">Apply New Service</h3>
                        <span class="material-symbols-outlined icon-md" style="color: var(--color-primary);">post_add</span>
                    </div>
                    <p class="text-body text-sm mb-4" style="line-height: 1.6;">
                        Submit a new service combination or update your rates. Our coordinator will review your listing before it goes live.
                    </p>

                    <% if (request.getAttribute("errorMessage") != null) {%>
                    <div style="background-color: #fee2e2; color: #dc2626; padding: 1rem; border-radius: 8px; margin-bottom: 1rem; font-weight: bold;">
                        <%= request.getAttribute("errorMessage")%>
                    </div>
                    <% }%>

                    <form action="<%= request.getContextPath()%>/SubmitListingServlet" method="POST" enctype="multipart/form-data" class="flex-col gap-4">

                        <div class="form-group">
                            <label class="form-label text-xs text-muted font-bold" style="text-transform: uppercase; letter-spacing: 0.05em;padding-top: 20px;">Cover Image</label>
                            <input type="file" name="serviceImage" class="form-control" accept="image/*" required>
                        </div>
                        
                        <div class="form-group">
                            <label class="form-label text-xs text-muted font-bold" style="text-transform: uppercase; letter-spacing: 0.05em;padding-top: 20px;" for="bio">About Me & My Experience</label>
                            <textarea id="bio" name="bio" rows="4" class="form-control" placeholder="I grew up on a farm with 4 dogs and 3 cats..." required></textarea>
                        </div>

                        <div class="form-group">
                            <label class="form-label font-bold">Service Type</label>

                            <% if (existingServices.size() >= 5) { %>
                            <div style="background-color: #fef3c7; color: #92400e; padding: 1rem; border-radius: 8px; font-weight: bold; margin-top: 0.5rem;">
                                You have already registered all 5 available services! Check your dashboard to edit them.
                            </div>
                            <select name="services" id="serviceTypeSelect" class="form-control" disabled style="display:none;">
                                <option value="">-- Maximum Services Reached --</option>
                            </select>
                            <% } else { %>
                            <select name="services" id="serviceTypeSelect" class="form-control" onchange="toggleServiceForms()" required>
                                <option value="">-- Select a Service --</option>
                                <% if (!existingServices.contains("Boarding")) { %><option value="Boarding">Pet Boarding</option><% } %>
                                <% if (!existingServices.contains("House Sitting")) { %><option value="House Sitting">House Sitting</option><% } %>
                                <% if (!existingServices.contains("Pet Daycare")) { %><option value="Pet Daycare">Pet Daycare</option><% } %>
                                <% if (!existingServices.contains("Grooming")) { %><option value="Grooming">Grooming</option><% } %>
                                <% if (!existingServices.contains("Dog Walking")) { %><option value="Dog Walking">Dog Walking</option><% } %>
                            </select>
                            <% }%>
                        </div>

                        <div id="boardingForm" style="display: none; padding: 1rem; background: #f8fafc; border-radius: 8px; margin-bottom: 1rem;">
                            <h4 class="font-bold mb-2">Facility Details</h4>
                            <div class="form-group">
                                <label class="form-label">Yard Type</label>
                                <select name="yardType" class="form-control">
                                    <option value="Fully Fenced">Fully Fenced</option>
                                    <option value="Unfenced">Unfenced / Apartment</option>
                                </select>
                            </div>
                            <div class="form-group">
                                <label class="form-label">Are pets allowed on furniture?</label>
                                <select name="furnitureAllowed" class="form-control">
                                    <option value="Yes">Yes</option>
                                    <option value="No">No</option>
                                </select>
                            </div>
                        </div>

                        <div id="walkingForm" style="display: none; padding: 1rem; background: #f8fafc; border-radius: 8px; margin-bottom: 1rem;">
                            <h4 class="font-bold mb-2">Dog Walking Details</h4>
                            <div class="form-group">
                                <label class="form-label">Standard Walk Duration</label>
                                <select name="walkDuration" class="form-control">
                                    <option value="30 mins">30 minutes</option>
                                    <option value="60 mins">60 minutes</option>
                                </select>
                            </div>
                            <div class="form-group">
                                <label class="form-label">Walk Environment</label>
                                <select name="walkEnvironment" class="form-control">
                                    <option value="Neighborhood">Local Neighborhood</option>
                                    <option value="Parks">Parks & Trails</option>
                                    <option value="Urban">Urban / City Streets</option>
                                </select>
                            </div>
                        </div>

                        <div id="sittingForm" style="display: none; padding: 1rem; background: #f8fafc; border-radius: 8px; margin-bottom: 1rem;">
                            <h4 class="font-bold mb-2">House Sitting Details</h4>
                            <div class="grid-2">
                                <div class="form-group mb-0">
                                    <label class="form-label">Max Time Away (Per Day)</label>
                                    <select name="maxTimeAway" class="form-control">
                                        <option value="0-2 Hours">0-2 Hours (Rarely leave)</option>
                                        <option value="2-4 Hours">2-4 Hours (Errands only)</option>
                                        <option value="4-8 Hours">4-8 Hours (Working hybrid)</option>
                                    </select>
                                </div>
                            </div>

                            <hr style="border:none; border-top: 1px dashed #cbd5e1; margin: 1rem 0;">
                            <h4 class="font-bold mb-2 text-sm text-muted">Custom Hourly Structure</h4>
                            <div class="grid-2">
                                <div class="form-group mb-0">
                                    <label class="form-label">Min. Hours (Covered by Base Price)</label>
                                    <input type="number" name="minHours" class="form-control" min="1" placeholder="e.g. 4">
                                </div>
                                <div class="form-group mb-0">
                                    <label class="form-label">Extra Hourly Rate (RM)</label>
                                    <input type="number" name="extraHourlyRate" class="form-control" step="0.01" min="0" placeholder="e.g. 15.00">
                                </div>
                            </div>
                            <p class="text-xs text-muted mt-2">Note: The "Base Price" entered below is your minimum fee. The Extra Hourly Rate applies to any time booked beyond your Min. Hours.</p>
                        </div>

                        <div id="groomingForm" style="display: none; padding: 1rem; background: #f8fafc; border-radius: 8px; margin-bottom: 1rem;">
                            <h4 class="font-bold mb-2">Grooming Details</h4>
                            <div class="form-group">
                                <label class="form-label">Max Pet Size Accepted</label>
                                <select name="maxGroomingSize" class="form-control">
                                    <option value="Small (< 10kg)">Small (< 10kg)</option>
                                    <option value="Medium (10 - 20kg)">Medium (10 - 20kg)</option>
                                    <option value="Large (> 20kg)">Large (> 20kg)</option>
                                    <option value="All Sizes">All Sizes</option>
                                </select>
                            </div>
                            <div class="form-group">
                                <label class="form-label">Includes Nail Trimming & Ear Cleaning?</label>
                                <select name="groomingExtras" class="form-control">
                                    <option value="Yes - Full Package">Yes - Full Package</option>
                                    <option value="No - Bath & Brush Only">No - Bath & Brush Only</option>
                                </select>
                            </div>
                        </div>

                        <div class="form-group mt-2">
                            <label class="form-label text-xs text-muted font-bold" style="text-transform: uppercase; letter-spacing: 0.05em;" for="pricePerDay">Base Price Per Session/Night</label>
                            <div class="flex-row align-center gap-2">
                                <span class="font-bold text-lg" style="color: var(--color-primary);">RM</span>
                                <input type="number" id="pricePerDay" name="pricePerDay" step="0.01" min="0" class="form-control" style="width: 150px; font-weight: bold; font-size: 1.1rem; margin-top: 0;" placeholder="0.00" required>
                            </div>
                        </div>

                        <div class="mt-4">
                            <button type="submit" class="btn btn-block" <%= existingServices.size() >= 5 ? "disabled style='background-color: #94a3b8; color: #fff; padding: 1rem; border-radius: 8px; font-weight: bold; border: none; font-size: 1rem; cursor: not-allowed;'" : "style='background-color: var(--color-primary, #000); color: #fff; padding: 1rem; border-radius: 8px; font-weight: bold; cursor: pointer; border: none; font-size: 1rem;'"%>>
                                <%= existingServices.size() >= 5 ? "Maximum Listings Reached" : "Submit for Review"%>
                            </button>
                        </div>

                    </form>
                </div>
            </main>
        </div>

        <jsp:include page="footer.jsp" />                        
    </body>
    <script>
        function toggleServiceForms() {
            var type = document.getElementById("serviceTypeSelect").value;

            // 1. Grab all the forms
            var boardingForm = document.getElementById("boardingForm");
            var walkingForm = document.getElementById("walkingForm");
            var sittingForm = document.getElementById("sittingForm");
            var groomingForm = document.getElementById("groomingForm");

            // 2. Hide everything by default
            if (boardingForm)
                boardingForm.style.display = "none";
            if (walkingForm)
                walkingForm.style.display = "none";
            if (sittingForm)
                sittingForm.style.display = "none";
            if (groomingForm)
                groomingForm.style.display = "none";

            // 3. Show the correct supplementary details block based on the exact name
            if (type === "Boarding" || type === "Pet Daycare") {
                if (boardingForm)
                    boardingForm.style.display = "block";
            } else if (type === "Dog Walking") {
                if (walkingForm)
                    walkingForm.style.display = "block";
            } else if (type === "House Sitting") {
                if (sittingForm)
                    sittingForm.style.display = "block";
            } else if (type === "Grooming") {
                if (groomingForm)
                    groomingForm.style.display = "block";
            }
        }
    </script>
</html>