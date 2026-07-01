<%@page import="dao.ReviewDAO"%>
<%@page import="model.Review"%>
<%@page import="java.util.List"%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User" %>
<%@ page import="dao.serviceListingDAO, model.serviceListing" %>
<%@ page import="org.json.JSONObject" %>
<%
    // Security & Cache Control
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);

    User user = (User) session.getAttribute("user");
    if (user == null || !"SITTER".equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    // 1. Grab ID and the Custom Counter Number from URL
    String listingIdStr = request.getParameter("listingId");
    String listNoStr = request.getParameter("listNo");

    serviceListingDAO dao = new serviceListingDAO();
    serviceListing myListing = null;

    if (listingIdStr != null && !listingIdStr.isEmpty()) {
        myListing = dao.getListingById(Integer.parseInt(listingIdStr));
    }

    if (myListing == null || myListing.getSitterId() != user.getUserId()) {
        response.sendRedirect(request.getContextPath() + "/viewListings.jsp");
        return;
    }

    // 2. Unpack the JSON Details
    JSONObject details = new JSONObject();
    if (myListing.getServiceDetails() != null && !myListing.getServiceDetails().isEmpty()) {
        details = new JSONObject(myListing.getServiceDetails());
    }

    String rawServices = myListing.getServices();
    String cleanServices = rawServices != null ? rawServices.replaceAll("[\\[\\]\"]", "").trim() : "Unknown";

    // 3. Decide what to display for the badge
    String displayBadge = (listNoStr != null && !listNoStr.isEmpty()) ? "SERVICE " + listNoStr : "SERVICE DETAILS";
%>

<!DOCTYPE html>
<html class="light" lang="en">
    <head>
        <meta charset="utf-8"/>
        <meta content="width=device-width, initial-scale=1.0" name="viewport"/>
        <title>Listing Details - PawStay</title>
        <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;700;800&display=swap" rel="stylesheet"/>
        <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&display=swap" rel="stylesheet"/>
        <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
    </head>
    <body>
        <div class="page-wrapper">
            <jsp:include page="navbar.jsp" />

            <main class="container mb-2" style="max-width: 1200px; margin-top: 2rem;">
                <div class="layout-sidebar">
                    <div class="flex-col gap-3">

                        <div class="card card-padding">
                            <div class="flex-row justify-between align-start mb-2">
                                <div class="flex-col">
                                    <span class="text-xs text-muted font-bold" style="letter-spacing: 0.05em;"><%= displayBadge%></span>
                                    <h2 class="list-item-title" style="font-size: 1.75rem;"><%= cleanServices%> Details</h2>
                                </div>
                                <span class="badge" style="background-color: #ecfdf5; color: #059669; font-size: 0.75rem; font-weight: 800; padding: 0.35rem 0.85rem; border-radius: 9999px; letter-spacing: 0.05em;"><%= myListing.getStatus().toUpperCase()%></span>
                            </div>

                            <p class="text-body mb-2" style="font-size: 1rem; line-height: 1.7;"><%= myListing.getBio()%></p>

                            <div class="divider-container" style="margin-bottom : 50px;">
                                <div class="divider-line-wrapper"><div class="divider-line"></div></div>
                            </div>

                            <h4 class="text-sm font-bold text-muted mb-3" style="letter-spacing: 0.05em;">SERVICE SPECIFICS</h4>

                            <div class="grid-2">
                                
                                <% if (cleanServices.equalsIgnoreCase("Boarding") || cleanServices.equalsIgnoreCase("Pet Daycare")) {%>
                                <div style="background-color: var(--bg-surface); border: 1px solid var(--border-color); border-left: 4px solid var(--color-primary); border-radius: 8px; padding: 1.25rem;">
                                    <div class="flex-row align-center gap-1 mb-1">
                                        <span class="material-symbols-outlined" style="color: var(--color-primary); font-size: 1.25rem;">grass</span>
                                        <p class="text-xs text-muted font-bold" style="margin: 0; letter-spacing: 0.05em;">YARD TYPE</p>
                                    </div>
                                    <p class="font-bold text-lg" style="color: var(--text-main); margin: 0; margin-top: 0.5rem;"><%= details.optString("yardType", "Not Specified")%></p>
                                </div>

                                <div style="background-color: var(--bg-surface); border: 1px solid var(--border-color); border-left: 4px solid var(--color-primary); border-radius: 8px; padding: 1.25rem;">
                                    <div class="flex-row align-center gap-1 mb-1">
                                        <span class="material-symbols-outlined" style="color: var(--color-primary); font-size: 1.25rem;">chair</span>
                                        <p class="text-xs text-muted font-bold" style="margin: 0; letter-spacing: 0.05em;">FURNITURE ALLOWED</p>
                                    </div>
                                    <p class="font-bold text-lg" style="color: var(--text-main); margin: 0; margin-top: 0.5rem;"><%= details.optString("furnitureAllowed", "Not Specified")%></p>
                                </div>

                                <% } else if (cleanServices.equalsIgnoreCase("Dog Walking")) {%>
                                <div style="background-color: var(--bg-surface); border: 1px solid var(--border-color); border-left: 4px solid var(--color-primary); border-radius: 8px; padding: 1.25rem;">
                                    <div class="flex-row align-center gap-1 mb-1">
                                        <span class="material-symbols-outlined" style="color: var(--color-primary); font-size: 1.25rem;">timer</span>
                                        <p class="text-xs text-muted font-bold" style="margin: 0; letter-spacing: 0.05em;">WALK DURATION</p>
                                    </div>
                                    <p class="font-bold text-lg" style="color: var(--text-main); margin: 0; margin-top: 0.5rem;"><%= details.optString("walkDuration", "Not Specified")%></p>
                                </div>

                                <div style="background-color: var(--bg-surface); border: 1px solid var(--border-color); border-left: 4px solid var(--color-primary); border-radius: 8px; padding: 1.25rem;">
                                    <div class="flex-row align-center gap-1 mb-1">
                                        <span class="material-symbols-outlined" style="color: var(--color-primary); font-size: 1.25rem;">map</span>
                                        <p class="text-xs text-muted font-bold" style="margin: 0; letter-spacing: 0.05em;">ENVIRONMENT</p>
                                    </div>
                                    <p class="font-bold text-lg" style="color: var(--text-main); margin: 0; margin-top: 0.5rem;"><%= details.optString("walkEnvironment", "Not Specified")%></p>
                                </div>
                                
                                <% } else if (cleanServices.equalsIgnoreCase("House Sitting")) {%>
                                <div style="background-color: var(--bg-surface); border: 1px solid var(--border-color); border-left: 4px solid var(--color-primary); border-radius: 8px; padding: 1.25rem;">
                                    <div class="flex-row align-center gap-1 mb-1">
                                        <span class="material-symbols-outlined" style="color: var(--color-primary); font-size: 1.25rem;">local_florist</span>
                                        <p class="text-xs text-muted font-bold" style="margin: 0; letter-spacing: 0.05em;">HOME CARE (MAIL/PLANTS)</p>
                                    </div>
                                    <p class="font-bold text-lg" style="color: var(--text-main); margin: 0; margin-top: 0.5rem;"><%= details.optString("homeCare", "Not Specified")%></p>
                                </div>

                                <div style="background-color: var(--bg-surface); border: 1px solid var(--border-color); border-left: 4px solid var(--color-primary); border-radius: 8px; padding: 1.25rem;">
                                    <div class="flex-row align-center gap-1 mb-1">
                                        <span class="material-symbols-outlined" style="color: var(--color-primary); font-size: 1.25rem;">schedule</span>
                                        <p class="text-xs text-muted font-bold" style="margin: 0; letter-spacing: 0.05em;">MAX TIME AWAY</p>
                                    </div>
                                    <p class="font-bold text-lg" style="color: var(--text-main); margin: 0; margin-top: 0.5rem;"><%= details.optString("maxTimeAway", "Not Specified")%></p>
                                </div>
                                
                                <% } else if (cleanServices.equalsIgnoreCase("Grooming")) {%>
                                <div style="background-color: var(--bg-surface); border: 1px solid var(--border-color); border-left: 4px solid var(--color-primary); border-radius: 8px; padding: 1.25rem;">
                                    <div class="flex-row align-center gap-1 mb-1">
                                        <span class="material-symbols-outlined" style="color: var(--color-primary); font-size: 1.25rem;">straighten</span>
                                        <p class="text-xs text-muted font-bold" style="margin: 0; letter-spacing: 0.05em;">MAX PET SIZE</p>
                                    </div>
                                    <p class="font-bold text-lg" style="color: var(--text-main); margin: 0; margin-top: 0.5rem;"><%= details.optString("maxGroomingSize", "Not Specified")%></p>
                                </div>

                                <div style="background-color: var(--bg-surface); border: 1px solid var(--border-color); border-left: 4px solid var(--color-primary); border-radius: 8px; padding: 1.25rem;">
                                    <div class="flex-row align-center gap-1 mb-1">
                                        <span class="material-symbols-outlined" style="color: var(--color-primary); font-size: 1.25rem;">spa</span>
                                        <p class="text-xs text-muted font-bold" style="margin: 0; letter-spacing: 0.05em;">GROOMING EXTRAS</p>
                                    </div>
                                    <p class="font-bold text-lg" style="color: var(--text-main); margin: 0; margin-top: 0.5rem;"><%= details.optString("groomingExtras", "Not Specified")%></p>
                                </div>
                                <% } %>
                                
                            </div>
                            
                            <div class="divider-container" style="margin-top: 30px;">
                                <div class="divider-line-wrapper"><div class="divider-line"></div></div>
                            </div>

                            <%
                                // 1. Fetch the reviews using your existing DAO method
                                ReviewDAO reviewDAO = new ReviewDAO();

                                int listId = Integer.parseInt(request.getParameter("listingId"));

                                List<Review> listingReviews = reviewDAO.getPublicReviewsByListingId(listId);
                            %>

                            <div class="card card-padding mt-4" style="border: 1px solid var(--border-color); border-radius: 12px; box-shadow: 0 1px 3px rgba(0,0,0,0.02); margin-bottom: 2rem;margin-top: 60px">

                                <div style="border-bottom: 1px solid var(--border-color); padding-bottom: 1rem; margin-bottom: 1.5rem;">
                                    <h3 class="font-bold text-xl">Service Reviews</h3>
                                    <p class="text-sm text-muted mt-1">What clients are saying about this specific service.</p>
                                </div>

                                <div class="flex-col gap-4">
                                    <% if (listingReviews == null || listingReviews.isEmpty()) { %>
                                    <p class="text-muted text-sm text-center py-4" style="border: 1px dashed var(--border-color); border-radius: 8px;">
                                        No reviews for this service yet.
                                    </p>
                                    <% } else {
                                        for (Review r : listingReviews) {
                                    %>
                                    <div style="border-bottom: 1px solid #f8fafc; padding-bottom: 1.5rem;">
                                        <div class="flex-row justify-between align-center mb-2">
                                            <span class="font-bold text-md" style="color: var(--text-main);"><%= r.getAuthorName()%></span>
                                            <span class="text-xs text-muted font-bold"><%= r.getCreatedAt().toString().substring(0, 10)%></span>
                                        </div>

                                        <div class="flex-row gap-1 mb-2">
                                            <% for (int star = 0; star < r.getRating(); star++) { %>
                                            <span class="material-symbols-outlined" style="color: #f59e0b; font-size: 16px; font-variation-settings: 'FILL' 1;">star</span>
                                            <% } %>
                                            <% for (int emptyStar = r.getRating(); emptyStar < 5; emptyStar++) { %>
                                            <span class="material-symbols-outlined" style="color: #cbd5e1; font-size: 16px;">star</span>
                                            <% }%>
                                        </div>

                                        <p class="text-sm" style="color: #475569; line-height: 1.5; margin: 0; font-style: italic;">
                                            "<%= r.getText()%>"
                                        </p>
                                    </div>
                                    <%  }
                                        }%>
                                </div>
                            </div>
                        </div>

                    </div>

                    <div class="sitter-sticky-widget" style="position: sticky; top: calc(var(--header-height) + 2rem);">
                        <div class="widget-primary-header">
                            <span class="text-lg font-bold">Pricing & Actions</span>
                            <span class="material-symbols-outlined icon-md">payments</span>
                        </div>
                        <div class="card-padding">
                            <div class="flex-col gap-1 text-center mb-2">
                                <span class="text-xs text-muted font-bold">BASE RATE</span>
                                <h3 class="list-item-title" style="font-size: 2rem;">RM <%= String.format("%.2f", myListing.getPricePerDay())%></h3>
                                <span class="text-xs text-muted"><%= (cleanServices.equalsIgnoreCase("Boarding") || cleanServices.equalsIgnoreCase("House Sitting") || cleanServices.equalsIgnoreCase("Pet Daycare")) ? "per night/day" : "per session" %></span>
                            </div>

                            <hr class="mb-3 mt-3" style="border:none; border-top: 1px solid var(--border-color);">

                            <a href="<%= request.getContextPath() %>/EditListing.jsp?listingId=<%= myListing.getListingId()%>" class="btn btn-primary w-full">
                                <span class="material-symbols-outlined icon-sm">edit</span> Edit Information
                            </a>
                            <p class="text-xs text-muted text-center mt-2" style="line-height: 1.5;">Note: Editing details will change your status back to 'Pending' for coordinator re-approval.</p>
                        </div>
                    </div>
                </div>

            </main>
        </div>
        <jsp:include page="footer.jsp" />                        
    </body>
</html>