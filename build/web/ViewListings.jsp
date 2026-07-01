<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User" %>
<%@ page import="dao.UserDAO" %>
<%@ page import="dao.serviceListingDAO, model.serviceListing" %>
<%@ page import="java.util.List" %>
<%
    // ==========================================
    // PREVENT BROWSER CACHING (SECURITY FIX)
    // ==========================================
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);

    // 1. Session Check
    User user = (User) session.getAttribute("user");
    if (user == null || !"SITTER".equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    // ==========================================
    // 2. UNIFIED SECURITY GATEKEEPER
    // ==========================================
    UserDAO userDAO = new UserDAO();
    String appStatus = userDAO.getApplicationStatus(user.getUserId());

    // ONLY redirect to onboarding if they literally have no application on file!
    if ("NONE".equalsIgnoreCase(appStatus)) {
        response.sendRedirect(request.getContextPath() + "/SitterOnboarding.jsp");
        return;
    }

    // 3. Fetch the Sitter's Service Listings (Only matters if "Approved", but safe to fetch)
    serviceListingDAO listingDAO = new serviceListingDAO();
    List<serviceListing> myListings = listingDAO.getAllListingsBySitterId(user.getUserId());
%>

<!DOCTYPE html>
<html class="light" lang="en">
    <head>
        <meta charset="utf-8"/>
        <meta content="width=device-width, initial-scale=1.0" name="viewport"/>
        <title>Manage Services - PawStay</title>

        <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;700;800&family=Noto+Sans:wght@400;500;700&display=swap" rel="stylesheet"/>
        <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&display=swap" rel="stylesheet"/>

        <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
        <style>
            /* Custom animation for the waiting logo */
            @keyframes gentle-pulse {
                0% {
                    transform: scale(1);
                    opacity: 1;
                }
                50% {
                    transform: scale(1.05);
                    opacity: 0.8;
                }
                100% {
                    transform: scale(1);
                    opacity: 1;
                }
            }
            .animate-pulse {
                animation: gentle-pulse 2s infinite ease-in-out;
            }
        </style>
    </head>
    <body>
        <div class="page-wrapper">
            <jsp:include page="navbar.jsp" />

            <%
                // =========================================================
                // SERVER-SIDE RENDERING: Choose what screen to show!
                // =========================================================
                if ("PENDING".equalsIgnoreCase(appStatus)) {
            %>
            <main class="container main-content" style="display: flex; justify-content: center; align-items: center; min-height: 65vh; padding: 2rem;">
                <div class="card card-padding" style="border: 1px solid var(--color-primary); border-radius: 16px; max-width: 500px; text-align: center; box-shadow: 0 10px 25px -5px rgba(0, 0, 0, 0.05); width: 100%;">
                    <div class="animate-pulse" style="width: 90px; height: 90px; background-color: #f0fdf4; color: var(--color-primary); border-radius: 50%; display: flex; align-items: center; justify-content: center; margin: 0 auto 1.5rem auto;">
                        <span class="material-symbols-outlined" style="font-size: 3.5rem;">hourglass_empty</span>
                    </div>
                    <h2 style="font-size: 1.75rem; font-weight: 800; color: var(--text-main); margin-bottom: 0.75rem;">Application Under Review</h2>
                    <p style="color: var(--text-muted); font-size: 1rem; line-height: 1.6; margin-bottom: 2rem;">
                        Your Sitter profile and background proofs have been successfully received! Our administrative team is currently reviewing your application.
                        <br><br><span style="font-weight: bold; color: var(--color-primary);">Please check back in 24 - 48 hours.</span>
                    </p>
                    <a href="<%= request.getContextPath() %>/SitterDashboard.jsp" class="btn btn-block" style="background-color: var(--color-primary); color: white; padding: 1rem; border-radius: 8px; font-weight: bold; text-decoration: none; display: inline-block;">
                        Return to Dashboard
                    </a>
                </div>
            </main>

            <% } else if ("REJECTED".equalsIgnoreCase(appStatus)) { %>
            <main class="container main-content" style="display: flex; justify-content: center; align-items: center; min-height: 65vh; padding: 2rem;">
                <div class="card card-padding" style="border: 1px solid #fca5a5; border-radius: 16px; max-width: 500px; text-align: center; box-shadow: 0 10px 25px -5px rgba(239, 68, 68, 0.1); width: 100%;">
                    <div style="width: 90px; height: 90px; background-color: #fee2e2; color: #dc2626; border-radius: 50%; display: flex; align-items: center; justify-content: center; margin: 0 auto 1.5rem auto;">
                        <span class="material-symbols-outlined" style="font-size: 3.5rem;">gpp_bad</span>
                    </div>
                    <h2 style="font-size: 1.75rem; font-weight: 800; color: #991b1b; margin-bottom: 0.75rem;">Application Not Approved</h2>
                    <p style="color: var(--text-muted); font-size: 1rem; line-height: 1.6; margin-bottom: 2rem;">
                        Unfortunately, your application did not meet PawStay's current safety or environment requirements. You must resubmit your background details with corrected information to proceed.
                    </p>
                    <a href="<%= request.getContextPath() %>/SitterOnboarding.jsp" class="btn btn-block" style="background-color: #dc2626; color: white; padding: 1rem; border-radius: 8px; font-weight: bold; text-decoration: none; display: inline-block;">
                        Re-Submit Application
                    </a>
                </div>
            </main>

            <% } else { %>
            <main class="container main-content" style="width: 100%; max-width: 1000px; margin-top: 2rem; margin-bottom: 2rem; max-width: 1200px; margin-left: auto; margin-right: auto;">
                <div class="card card-padding" id="services">
                    <div class="flex-row justify-between align-center" style="border-bottom: 1px solid var(--border-color); padding-bottom: 1rem;">
                        <div>
                            <h3 class="font-bold text-2xl">My Active Services</h3>
                            <p class="text-sm text-muted mt-1">Manage and view details for your approved listings.</p>
                        </div>
                        <div class="flex-row gap-2">
                            <a href="<%= request.getContextPath() %>/ApplicationHistory.jsp" class="btn btn-sm" style="background-color: #f1f5f9; color: #475569;">
                                <span class="material-symbols-outlined icon-sm">history</span> History
                            </a>
                            <a href="<%= request.getContextPath() %>/submitListing.jsp" class="btn btn-sm" style="background-color: var(--color-primary); color: white;">
                                <span class="material-symbols-outlined icon-sm">add</span> New Listing
                            </a>
                        </div>
                    </div>

                    <div style="display: grid; grid-template-columns: repeat(auto-fill, minmax(400px, 1fr)); gap: 1.5rem; margin-top: 2rem;">
                        <%
                            boolean hasApprovedListings = false;
                            if (myListings != null && !myListings.isEmpty()) {
                                for (serviceListing checkListing : myListings) {
                                    if ("Approved".equals(checkListing.getStatus())) {
                                        hasApprovedListings = true;
                                        break;
                                    }
                                }
                            }

                            if (!hasApprovedListings) {
                        %>
                        <div style="grid-column: 1 / -1; text-align: center; padding: 4rem 0; background: #f8fafc; border-radius: 12px; border: 1px dashed #cbd5e1;">
                            <span class="material-symbols-outlined text-muted mb-2" style="font-size: 3rem; opacity: 0.5;">inventory_2</span>
                            <p class="text-muted font-bold">You don't have any active service listings yet.</p>
                            <p class="text-muted text-sm mt-1">Submit a new listing to start accepting bookings.</p>
                        </div>
                        <%
                        } else {
                            int displayCounter = 1;
                            for (serviceListing listing : myListings) {
                                if (!"Approved".equals(listing.getStatus())) {
                                    continue;
                                }
                                String rawServices = listing.getServices();
                                String cleanServices = rawServices != null ? rawServices.replaceAll("[\\[\\]\"]", "").replace(",", ", ") : "None";
                        %>
                        <div style="border: 1px solid var(--border-color); border-radius: 12px; background-color: var(--bg-body); display: flex; flex-direction: column; overflow: hidden; box-shadow: 0 2px 4px rgba(0,0,0,0.02);">
                            <div style="display: flex; justify-content: space-between; align-items: center; padding: 1rem 1.5rem; background-color: var(--color-primary); border-bottom: 1px solid var(--border-color);">
                                <span style="font-weight: 700; color: white; font-size: 0.85rem; letter-spacing: 0.05em;">LISTING <%= displayCounter++%></span>
                                <span class="badge" style="background-color: #ecfdf5; color: #059669; font-size: 0.7rem; font-weight: 800; padding: 0.25rem 0.75rem; border-radius: 9999px; letter-spacing: 0.05em;">ACTIVE</span>
                            </div>
                            <div style="border: 1px solid #e2e8f0; border-radius: 5px; background-color: #ffffff; display: flex; flex-direction: column; overflow: hidden; box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05), 0 2px 4px -1px rgba(0, 0, 0, 0.03); ">
                                <div style="padding: 1.5rem; flex-grow: 1;">
                                    <div style="display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 1rem;">
                                        <h4 style="font-size: 1.35rem; font-weight: 800; color: #0f172a; margin: 0; display: flex; align-items: center; gap: 0.5rem;">
                                            <% if (cleanServices.toLowerCase().contains("boarding")) { %>
                                            <span class="material-symbols-outlined" style="color: var(--color-primary); font-size: 1.4rem;">home_work</span>
                                            <% } else if (cleanServices.toLowerCase().contains("walking")) { %>
                                            <span class="material-symbols-outlined" style="color: var(--color-primary); font-size: 1.4rem;">directions_walk</span>
                                            <% } else { %>
                                            <span class="material-symbols-outlined" style="color: var(--color-primary); font-size: 1.4rem;">pets</span>
                                            <% }%>
                                            <%= cleanServices%>
                                        </h4>
                                        <div style="text-align: right;">
                                            <span style="font-size: 1.35rem; font-weight: 800; color: #0f172a;">RM <%= String.format("%.2f", listing.getPricePerDay())%></span>
                                            <span style="font-size: 0.85rem; color: #64748b; font-weight: 500; display: block; margin-top: -2px;">per day</span>
                                        </div>
                                    </div>
                                    <p style="font-size: 0.95rem; height: 55px; color: #475569; line-height: 1.6; margin: 0; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden; text-overflow: ellipsis;">
                                        <%= listing.getBio()%>
                                    </p>
                                </div>
                                <div style="padding: 1rem 1.5rem; border-top: 1px solid #f1f5f9; background-color: #f8fafc; display: flex; justify-content: space-between; align-items: center;">
                                    <span style="font-size: 0.8rem; color: #94a3b8; font-weight: 600;">Manage Service</span>
                                    <a href="<%= request.getContextPath() %>/ListingDetail.jsp?listingId=<%= listing.getListingId()%>&listNo=<%= displayCounter - 1%>" style="display: inline-flex; align-items: center; gap: 0.25rem; font-weight: 800; color: var(--color-primary); text-decoration: none; font-size: 0.95rem;">
                                        View Details <span class="material-symbols-outlined" style="font-size: 1.1rem;">arrow_forward</span>
                                    </a>
                                </div>
                            </div>
                        </div>
                        <%      }
                            }
                        %>
                    </div>
                </div>
            </main>
            <% } // End of the massive Server-Side IF statement! %>

        </div>

        <div id="successModal" style="display: none; position: fixed; top: 0; left: 0; width: 100vw; height: 100vh; background-color: rgba(0, 0, 0, 0.4); z-index: 9999; justify-content: center; align-items: center; backdrop-filter: blur(2px);">
            <div style="background-color: var(--bg-body, #fff); padding: 2.5rem 2rem; border-radius: 16px; max-width: 400px; width: 90%; text-align: center; box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.1), 0 10px 10px -5px rgba(0, 0, 0, 0.04); animation: slideUp 0.3s ease-out;">
                <div style="width: 80px; height: 80px; border-radius: 50%; background-color: #dcfce7; color: #16a34a; display: flex; justify-content: center; align-items: center; margin: 0 auto 1.5rem auto;">
                    <span class="material-symbols-outlined" style="font-size: 40px;">check_circle</span>
                </div>
                <h2 style="font-weight: 800; font-size: 1.5rem; margin-bottom: 0.5rem; color: var(--text-main);">Listing Submitted!</h2>
                <p style="color: var(--text-muted); font-size: 0.95rem; line-height: 1.5; margin-bottom: 2rem;">
                    Your service listing has been sent to the coordinator for review. You can track its status in history.
                </p>
                <button id="closeModalBtn" style="background-color: var(--color-primary); color: white; width: 100%; padding: 0.85rem; border: none; border-radius: 8px; font-weight: bold; font-size: 1rem; cursor: pointer; transition: opacity 0.2s;">
                    Got it, thanks!
                </button>
            </div>
        </div>
        <jsp:include page="footer.jsp" />                        
    </body>

    <script>
        function toggleServiceForms() {
            // ... your existing code ...
        }

        // --- NEW: URL Parameter Check & Modal Trigger ---
        document.addEventListener('DOMContentLoaded', function () {
            const urlParams = new URLSearchParams(window.location.search);

            if (urlParams.get('msg') === 'success') {
                const modal = document.getElementById('successModal');
                const closeBtn = document.getElementById('closeModalBtn');

                if (modal) {
                    modal.style.display = 'flex';
                }

                if (closeBtn) {
                    closeBtn.addEventListener('click', function () {
                        modal.style.display = 'none';
                    });
                }

                // Clean the URL so the modal doesn't pop up again on refresh
                window.history.replaceState({}, document.title, window.location.pathname);
            }
        });
    </script>
</html>