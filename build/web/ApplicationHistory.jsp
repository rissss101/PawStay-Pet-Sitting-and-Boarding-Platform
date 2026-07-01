<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User" %>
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

    // 2. Fetch the Sitter's Service Listings
    serviceListingDAO listingDAO = new serviceListingDAO();
    List<serviceListing> myListings = listingDAO.getAllListingsBySitterId(user.getUserId());
%>

<!DOCTYPE html>
<html class="light" lang="en">
    <head>
        <meta charset="utf-8"/>
        <meta content="width=device-width, initial-scale=1.0" name="viewport"/>
        <title>Application History - PawStay</title>

        <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;700;800&family=Noto+Sans:wght@400;500;700&display=swap" rel="stylesheet"/>
        <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&display=swap" rel="stylesheet"/>

        <link rel="stylesheet" href="style.css">
    </head>
    <body>
        <div class="page-wrapper">
            <jsp:include page="navbar.jsp" />

            <main class="container main-content w-full" style="width: 100%; max-width: 1000px; margin-top: 2rem; margin-bottom: 3rem; margin-left: auto; margin-right: auto;">

                <div class="flex-row justify-between align-center mb-2 w-full" style="border-bottom: 1px solid var(--border-color); padding-bottom: 1rem; margin-bottom: 2rem;">
                    <div>
                        <h3 class="font-bold text-3xl">Application History</h3>
                        <p class="text-sm text-muted mt-1">Track the status of all your past and present service submissions.</p>
                    </div>
                </div>

                <div class="flex-col gap-4 w-full">
                    <%
                        if (myListings == null || myListings.isEmpty()) {
                    %>
                    <div style="text-align: center; padding: 4rem 0; background: #f8fafc; border-radius: 12px; border: 1px dashed #cbd5e1;">
                        <span class="material-symbols-outlined text-muted mb-2" style="font-size: 3rem; opacity: 0.5;">history</span>
                        <p class="text-muted font-bold">You haven't submitted any service listings yet.</p>
                    </div>
                    <%
                    } else {
                        // Start the counter at the total size
                        int counter = myListings.size();

                        for (serviceListing listing : myListings) {
                            String rawServices = listing.getServices();

                            String cleanServices = "General Service";
                            if (rawServices != null && !rawServices.trim().equalsIgnoreCase("null") && !rawServices.trim().isEmpty()) {
                                cleanServices = rawServices.replaceAll("[\\[\\]\"]", "").replace(",", ", ");
                            }

                            // NEW: Map the database status directly to the header's background color
                            String statusIcon = "schedule";
                            String headerBgColor = "#64748b"; // Slate 500 for Pending

                            if ("Approved".equalsIgnoreCase(listing.getStatus())) {
                                statusIcon = "check_circle";
                                headerBgColor = "var(--color-primary)";
                            } else if ("Rejected".equalsIgnoreCase(listing.getStatus())) {
                                statusIcon = "cancel";
                                headerBgColor = "var(--color-danger)";
                            }
                    %>

                    <div class="card w-full" style="display: flex;margin-bottom: 20px; flex-direction: column; transition: transform 0.2s, box-shadow 0.2s;" onmouseover="this.style.transform = 'translateY(-2px)'; this.style.boxShadow = 'var(--shadow-md)';" onmouseout="this.style.transform = 'translateY(0)'; this.style.boxShadow = 'var(--shadow-sm)';">

                        <div class="flex-row justify-between align-center" style="padding: 1rem 1.25rem; background-color: <%= headerBgColor%>; color: #ffffff;">
                            <span style="font-size: 0.85rem; font-weight: 800; letter-spacing: 0.05em; opacity: 0.9;">APP #<%= counter--%></span>

                            <span style="display: inline-flex; align-items: center; gap: 0.25rem; background-color: rgba(255, 255, 255, 0.2); padding: 0.25rem 0.75rem; border-radius: 9999px; font-size: 0.75rem; font-weight: 700;">
                                <span class="material-symbols-outlined icon-sm"><%= statusIcon%></span> 
                                <%= listing.getStatus().toUpperCase()%>
                            </span>
                        </div>

                        <div style="padding: 1.25rem; flex-grow: 1; display: flex; flex-direction: column;">
                            <h3 style="font-size: 1.25rem; font-weight: 800; color: var(--text-main); margin-bottom: 0.75rem;"><%= cleanServices%></h3>

                            <p style="font-size: 0.95rem; color: var(--text-muted); line-height: 1.6; margin-bottom: 1.5rem; display: -webkit-box; -webkit-line-clamp: 3; -webkit-box-orient: vertical; overflow: hidden; text-overflow: ellipsis; flex-grow: 1;">
                                <%= listing.getBio() != null ? listing.getBio() : "No description provided."%>
                            </p>

                            <div style="background-color: var(--bg-body); border-radius: 8px; padding: 0.75rem; display: flex; justify-content: space-between; align-items: center;">
                                <span style="font-size: 0.75rem; font-weight: 700; color: var(--text-muted); letter-spacing: 0.05em;">PROPOSED RATE</span>
                                <span style="font-size: 1.1rem; font-weight: 800; color: var(--color-primary);">RM <%= String.format("%.2f", listing.getPricePerDay())%></span>
                            </div>
                        </div>

                    </div>

                    <%      }
                        }
                    %>
                </div>

            </main>
        </div>
        <jsp:include page="footer.jsp" />                        
    </body>
</html>