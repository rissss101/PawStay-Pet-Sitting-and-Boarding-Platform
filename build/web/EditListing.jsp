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

    // 1. Fetch the specific listing to edit
    String listingIdStr = request.getParameter("listingId");
    serviceListingDAO dao = new serviceListingDAO();
    serviceListing myListing = null;

    if (listingIdStr != null && !listingIdStr.isEmpty()) {
        myListing = dao.getListingById(Integer.parseInt(listingIdStr));
    }

    // Security Check: Make sure it exists and belongs to this Sitter
    if (myListing == null || myListing.getSitterId() != user.getUserId()) {
        response.sendRedirect(request.getContextPath() + "/viewListings.jsp");
        return;
    }

    // 2. Clean the Service Type string
    String rawServices = myListing.getServices();
    String cleanServiceType = rawServices != null ? rawServices.replaceAll("[\\[\\]\"]", "").trim() : "";

    // 3. Unpack the JSON Details so we can pre-fill the form
    JSONObject details = new JSONObject();
    if (myListing.getServiceDetails() != null && !myListing.getServiceDetails().isEmpty()) {
        details = new JSONObject(myListing.getServiceDetails());
    }

    // Extract variables specifically for pre-filling (All 5 Services)
    String yardType = details.optString("yardType", "");
    String furnitureAllowed = details.optString("furnitureAllowed", "");
    String walkDuration = details.optString("walkDuration", "");
    String walkEnvironment = details.optString("walkEnvironment", "");
    String homeCare = details.optString("homeCare", "");
    String maxTimeAway = details.optString("maxTimeAway", "");
    String minHours = details.optString("minHours", "");
    String extraHourlyRate = details.optString("extraHourlyRate", "");
    String maxGroomingSize = details.optString("maxGroomingSize", "");
    String groomingExtras = details.optString("groomingExtras", "");
%>

<!DOCTYPE html>
<html class="light" lang="en">
    <head>
        <meta charset="utf-8"/>
        <meta content="width=device-width, initial-scale=1.0" name="viewport"/>
        <title>Edit Listing - PawStay</title>
        <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;700;800&display=swap" rel="stylesheet"/>
        <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&display=swap" rel="stylesheet"/>
        <link rel="stylesheet" href="<%= request.getContextPath()%>/style.css">
    </head>
    <body>
        <div class="page-wrapper">
            <jsp:include page="navbar.jsp" />

            <main class="container main-content" style="max-width: 1000px; margin-top: 2rem; margin-bottom: 3rem; margin-left: auto; margin-right: auto;">

                <div class="flex-row justify-between align-center mb-2" style="border-bottom: 1px solid var(--border-color); padding-bottom: 1rem; margin-bottom: 2rem;">
                    <div>
                        <h3 class="font-bold text-3xl">Edit Listing</h3>
                        <p class="text-sm text-muted mt-1">Update your <%= cleanServiceType%> service details.</p>
                    </div>
                    <a href="<%= request.getContextPath()%>/ListingDetail.jsp?listingId=<%= myListing.getListingId()%>" class="btn btn-outline">
                        <span class="material-symbols-outlined icon-sm">close</span> Cancel
                    </a>
                </div>

                <div style="background-color: #fffbeb; border: 1px solid #fde68a; padding: 1rem; border-radius: 8px; margin-bottom: 1.5rem; display: flex; gap: 0.75rem; align-items: flex-start;">
                    <span class="material-symbols-outlined" style="color: #d97706;">warning</span>
                    <p class="text-sm" style="color: #92400e; line-height: 1.5; margin: 0;">
                        <strong>Important:</strong> Saving changes will temporarily pause this listing and change its status to <strong>Pending</strong> until our Coordinator reviews and approves your updates.
                    </p>
                </div>

                <div class="card card-padding">
                    <form action="<%= request.getContextPath()%>/UpdateListingServlet" method="POST" enctype="multipart/form-data" class="flex-col gap-3">

                        <input type="hidden" name="listingId" value="<%= myListing.getListingId()%>">
                        <input type="hidden" name="services" value="<%= cleanServiceType%>">

                        <div class="form-group mb-0 mt-3">
                            <label class="form-label text-xs text-muted font-bold" style="text-transform: uppercase; letter-spacing: 0.05em;">Update Cover Image</label>
                            <input type="file" name="serviceImage" class="form-control" accept="image/*">
                            <span class="text-xs text-muted">Leave empty to keep your current image.</span>
                        </div>
                        
                        <div class="form-group mb-0">
                            <label class="form-label">Service Description</label>
                            <textarea name="bio" class="form-control" rows="5" required placeholder="Describe your experience and what pets can expect..."><%= myListing.getBio()%></textarea>
                        </div>

                        <div class="form-group mb-0">
                            <label class="form-label">Base Rate (RM)</label>
                            <input type="number" name="pricePerDay" class="form-control" step="0.01" min="1" value="<%= myListing.getPricePerDay()%>" required>
                            <span class="text-xs text-muted">For House Sitting, this is your minimum base rate. For others, it is your per session/night rate.</span>
                        </div>

                        <% if ("Boarding".equalsIgnoreCase(cleanServiceType) || "Pet Daycare".equalsIgnoreCase(cleanServiceType)) {%>
                        <div class="divider-container" style="margin: 1.5rem 0;">
                            <div class="divider-line-wrapper"><div class="divider-line"></div></div>
                            <div class="divider-text-wrapper"><span class="divider-text">Facility Details</span></div>
                        </div>
                        <div class="grid-2">
                            <div class="form-group mb-0">
                                <label class="form-label">Yard Type</label>
                                <select name="yardType" class="form-control" required>
                                    <option value="Unfenced" <%= "Unfenced".equals(yardType) ? "selected" : ""%>>Unfenced / Apartment</option>
                                    <option value="Fully Fenced" <%= "Fully Fenced".equals(yardType) ? "selected" : ""%>>Fully Fenced</option>
                                </select>
                            </div>
                            <div class="form-group mb-0">
                                <label class="form-label">Furniture Allowed?</label>
                                <select name="furnitureAllowed" class="form-control" required>
                                    <option value="Yes" <%= "Yes".equals(furnitureAllowed) ? "selected" : ""%>>Yes</option>
                                    <option value="No" <%= "No".equals(furnitureAllowed) ? "selected" : ""%>>No</option>
                                </select>
                            </div>
                        </div>

                        <% } else if ("Dog Walking".equalsIgnoreCase(cleanServiceType)) {%>
                        <div class="divider-container" style="margin: 1.5rem 0;">
                            <div class="divider-line-wrapper"><div class="divider-line"></div></div>
                            <div class="divider-text-wrapper"><span class="divider-text">Walking Details</span></div>
                        </div>
                        <div class="grid-2">
                            <div class="form-group mb-0">
                                <label class="form-label">Standard Walk Duration</label>
                                <select name="walkDuration" class="form-control" required>
                                    <option value="30 mins" <%= "30 mins".equals(walkDuration) ? "selected" : ""%>>30 minutes</option>
                                    <option value="60 mins" <%= "60 mins".equals(walkDuration) ? "selected" : ""%>>60 minutes</option>
                                </select>
                            </div>
                            <div class="form-group mb-0">
                                <label class="form-label">Walk Environment</label>
                                <select name="walkEnvironment" class="form-control" required>
                                    <option value="Neighborhood" <%= "Neighborhood".equals(walkEnvironment) ? "selected" : ""%>>Local Neighborhood</option>
                                    <option value="Parks" <%= "Parks".equals(walkEnvironment) ? "selected" : ""%>>Parks & Trails</option>
                                    <option value="Urban" <%= "Urban".equals(walkEnvironment) ? "selected" : ""%>>Urban / City Streets</option>
                                </select>
                            </div>
                        </div>

                        <% } else if ("House Sitting".equalsIgnoreCase(cleanServiceType)) {%>
                        <div class="divider-container" style="margin: 1.5rem 0;">
                            <div class="divider-line-wrapper"><div class="divider-line"></div></div>
                            <div class="divider-text-wrapper"><span class="divider-text">House Sitting Details</span></div>
                        </div>
                        <div class="grid-2">
                            <div class="form-group mb-0">
                                <label class="form-label">Max Time Away (Per Day)</label>
                                <select name="maxTimeAway" class="form-control">
                                    <option value="0-2 Hours" <%= "0-2 Hours".equals(maxTimeAway) ? "selected" : ""%>>0-2 Hours (Rarely leave)</option>
                                    <option value="2-4 Hours" <%= "2-4 Hours".equals(maxTimeAway) ? "selected" : ""%>>2-4 Hours (Errands only)</option>
                                    <option value="4-8 Hours" <%= "4-8 Hours".equals(maxTimeAway) ? "selected" : ""%>>4-8 Hours (Working hybrid)</option>
                                </select>
                            </div>
                        </div>
                        <hr style="border:none; border-top: 1px dashed #cbd5e1; margin: 1rem 0;">
                        <h4 class="font-bold mb-2 text-sm text-muted">Custom Hourly Structure</h4>
                        <div class="grid-2">
                            <div class="form-group mb-0">
                                <label class="form-label">Min. Hours (Covered by Base Price)</label>
                                <input type="number" name="minHours" class="form-control" min="1" placeholder="e.g. 4" value="<%= minHours%>">
                            </div>
                            <div class="form-group mb-0">
                                <label class="form-label">Extra Hourly Rate (RM)</label>
                                <input type="number" name="extraHourlyRate" class="form-control" step="0.01" min="0" placeholder="e.g. 15.00" value="<%= extraHourlyRate%>">
                            </div>
                        </div>

                        <% } else if ("Grooming".equalsIgnoreCase(cleanServiceType)) {%>
                        <div class="divider-container" style="margin: 1.5rem 0;">
                            <div class="divider-line-wrapper"><div class="divider-line"></div></div>
                            <div class="divider-text-wrapper"><span class="divider-text">Grooming Details</span></div>
                        </div>
                        <div class="grid-2">
                            <div class="form-group mb-0">
                                <label class="form-label">Max Pet Size Accepted</label>
                                <select name="maxGroomingSize" class="form-control">
                                    <option value="Small (< 10kg)" <%= "Small (< 10kg)".equals(maxGroomingSize) ? "selected" : ""%>>Small (< 10kg)</option>
                                    <option value="Medium (10 - 20kg)" <%= "Medium (10 - 20kg)".equals(maxGroomingSize) ? "selected" : ""%>>Medium (10 - 20kg)</option>
                                    <option value="Large (> 20kg)" <%= "Large (> 20kg)".equals(maxGroomingSize) ? "selected" : ""%>>Large (> 20kg)</option>
                                    <option value="All Sizes" <%= "All Sizes".equals(maxGroomingSize) ? "selected" : ""%>>All Sizes</option>
                                </select>
                            </div>
                            <div class="form-group mb-0">
                                <label class="form-label">Includes Nail Trimming & Ear Cleaning?</label>
                                <select name="groomingExtras" class="form-control">
                                    <option value="Yes - Full Package" <%= "Yes - Full Package".equals(groomingExtras) ? "selected" : ""%>>Yes - Full Package</option>
                                    <option value="No - Bath & Brush Only" <%= "No - Bath & Brush Only".equals(groomingExtras) ? "selected" : ""%>>No - Bath & Brush Only</option>
                                </select>
                            </div>
                        </div>
                        <% }%>

                        <hr style="border:none; border-top: 1px solid var(--border-color); margin: 1rem 0;">

                        <div class="flex-row justify-between align-center">
                            <div>
                                <button type="button" class="btn" style="background-color: #fef2f2; color: #dc2626; border: 1px solid #f87171; padding: 0.6rem 1.2rem; border-radius: 8px; cursor: pointer; font-weight: bold;" onclick="if (confirm('Are you sure you want to permanently delete this service listing? This action cannot be undone.')) {
                                            document.getElementById('deleteForm').submit();
                                        }">
                                    <span class="material-symbols-outlined icon-sm" style="vertical-align: middle;">delete_forever</span> Delete Listing
                                </button>
                            </div>

                            <div class="flex-row gap-2">
                                <a href="<%= request.getContextPath()%>/ListingDetail.jsp?listingId=<%= myListing.getListingId()%>" class="btn btn-outline" style="padding: 0.6rem 1.2rem;">Cancel</a>
                                <button type="submit" class="btn btn-primary" style="padding: 0.6rem 1.2rem;">
                                    <span class="material-symbols-outlined icon-sm" style="vertical-align: middle;">save</span> Submit Updates
                                </button>
                            </div>
                        </div>
                    </form>

                    <form id="deleteForm" action="<%= request.getContextPath()%>/DeleteListingServlet" method="POST" style="display: none;">
                        <input type="hidden" name="listingId" value="<%= myListing.getListingId()%>">
                    </form>

                </div>
            </main>
        </div>
        <jsp:include page="footer.jsp" />                        
    </body>
</html>