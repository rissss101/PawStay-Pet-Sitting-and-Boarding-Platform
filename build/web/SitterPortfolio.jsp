<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User, model.Address" %>
<%@ page import="model.SitterPublicProfile" %>
<%@ page import="dao.AddressDAO, dao.UserDAO" %>
<%@ page import="dao.serviceListingDAO, model.serviceListing" %>
<%@ page import="dao.ReviewDAO" %>
<%@ page import="model.Review" %>
<%@ page import="java.util.List" %>
<%
    // ==========================================
    // PREVENT BROWSER CACHING (SECURITY FIX)
    // ==========================================
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);

    // 1. Session Check (Just make sure SOMEONE is logged in)
    User loggedInUser = (User) session.getAttribute("user");
    if (loggedInUser == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    // 2. Grab the profile object passed by the ViewProfileServlet
    serviceListing profile = (serviceListing) request.getAttribute("profile");
    int targetSitterId = (profile != null) ? profile.getSitterId() : (request.getParameter("sitterId") != null ? Integer.parseInt(request.getParameter("sitterId")) : 1);

    // 3. Fetch the Sitter's User Object
    UserDAO userDAO = new UserDAO();
    User sitter = userDAO.getUserById(targetSitterId);

    // Safety check
    if (sitter == null || !"SITTER".equals(sitter.getRole())) {
        out.println("<h2 style='text-align:center; padding: 2rem;'>Sitter profile not found.</h2>");
        return;
    }

    // 4. Fetch Additional Data (Address)
    AddressDAO addressDAO = new AddressDAO();
    Address address = addressDAO.getAddressByUserId(sitter.getUserId());
    String location = (address != null && address.getCity() != null) ? address.getCity() : "Location Not Set";

    // 5. Fetch the Sitter's Service Listing
    serviceListingDAO listingDAO = new serviceListingDAO();
    List<serviceListing> myListings = listingDAO.getAllListingsBySitterId(sitter.getUserId());

    // 6. Fetch Public Reviews & Calculate Average
    ReviewDAO dashboardReviewDAO = new ReviewDAO();
    List<Review> myReviews = dashboardReviewDAO.getPublicReviewsForSitter(sitter.getUserId());

    double averageRating = 0.0;
    if (myReviews != null && !myReviews.isEmpty()) {
        double totalStars = 0;
        for (Review r : myReviews) {
            totalStars += r.getRating();
        }
        averageRating = totalStars / myReviews.size();
    }

    // 7. Fetch the Public Profile Data for THIS specific sitter
    SitterPublicProfile publicProfile = new SitterPublicProfile();
    try (java.sql.Connection conn = util.DBConnection.getConnection()) {
        String sql = "SELECT bio, skills, galleryImages FROM sitter_public_profile WHERE sitterId = ?";
        try (java.sql.PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, sitter.getUserId());
            try (java.sql.ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    publicProfile.setBio(rs.getString("bio"));
                    publicProfile.setSkills(rs.getString("skills"));
                    publicProfile.setGalleryImages(rs.getString("galleryImages"));
                }
            }
        }
    } catch (Exception e) {
        e.printStackTrace();
    }

    // Safely format the data for the UI
    String displayBio = (publicProfile.getBio() != null && !publicProfile.getBio().isEmpty())
            ? publicProfile.getBio()
            : "This sitter hasn't written a bio yet.";

    String rawSkills = publicProfile.getSkills();
    String rawGallery = publicProfile.getGalleryImages();
%>

<!DOCTYPE html>
<html class="light" lang="en">
    <head>
        <meta charset="utf-8"/>
        <meta content="width=device-width, initial-scale=1.0" name="viewport"/>
        <title>PawStay - <%= sitter.getName()%>'s Portfolio</title>

        <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;700;800&family=Noto+Sans:wght@400;500;700&display=swap" rel="stylesheet"/>
        <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&display=swap" rel="stylesheet"/>

        <link rel="stylesheet" href="<%= request.getContextPath()%>/style.css">

        <style>
            /* Custom Scrollbar for horizontal sliders */
            .horizontal-slider::-webkit-scrollbar {
                height: 8px;
            }
            .horizontal-slider::-webkit-scrollbar-track {
                background: #f1f5f9;
                border-radius: 4px;
            }
            .horizontal-slider::-webkit-scrollbar-thumb {
                background: #cbd5e1;
                border-radius: 4px;
            }
            .horizontal-slider::-webkit-scrollbar-thumb:hover {
                background: #94a3b8;
            }
        </style>
    </head>
    <body>
        <div class="page-wrapper">
            <jsp:include page="navbar.jsp" />

            <main class="container main-content" style="margin-top: 2rem; margin-bottom: 2rem;">

                <div class="sitter-hero-wrapper">
                    <div class="sitter-cover-photo" style="background-image: url('https://img.magnific.com/premium-photo/five-curious-cats-peek_303714-21841.jpg?semt=ais_hybrid&w=740&q=80');">
                        <div class="profile-cover-overlay"></div>
                    </div>

                    <div class="sitter-profile-header">
                        <div style="display: flex; gap: 1.5rem; align-items: flex-end; flex-wrap: wrap;">

                            <div class="sitter-avatar-wrapper">
                                <div class="sitter-avatar-img" style="background-image: url('<%= request.getContextPath()%>/images/<%= sitter.getProfileImage()%>');"></div>
                                <div class="sitter-verified-icon">
                                    <span class="material-symbols-outlined icon-sm">verified</span>
                                </div>
                            </div>

                            <div class="sitter-info-block" style="padding-bottom: 0.5rem; margin-top: 5rem;">
                                <h1 class="sitter-name"><%= sitter.getName()%></h1>
                                <div class="flex-row gap-1 mt-1">
                                    <span class="material-symbols-outlined icon-sm" style="color: var(--color-success);">shield</span>
                                    <span class="text-sm font-bold" style="color: var(--color-success);">Verified Sitter</span>
                                    <span class="text-muted hidden-mobile">•</span>
                                    <span class="text-sm text-muted"><%= location%></span>
                                </div>

                                <div class="flex-row gap-1 mt-1">
                                    <div class="flex-row" style="color: var(--color-primary);">
                                        <span class="material-symbols-outlined icon-sm icon-filled">star</span>
                                        <span class="material-symbols-outlined icon-sm icon-filled">star</span>
                                        <span class="material-symbols-outlined icon-sm icon-filled">star</span>
                                        <span class="material-symbols-outlined icon-sm icon-filled">star</span>
                                        <span class="material-symbols-outlined icon-sm <%= averageRating >= 4.5 ? "icon-filled" : ""%>">star_half</span>
                                    </div>
                                    <span class="font-bold"><%= String.format("%.1f", averageRating)%></span>
                                    <span class="text-sm text-muted">(<%= myReviews != null ? myReviews.size() : 0%> Reviews)</span>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="sitter-tabs mt-4">                
                    <div class="layout-sidebar">

                        <div class="flex-col gap-2">

                            <div class="sitter-tabs">
                                <a href="#about" class="sitter-tab-link active">About</a>
                                <a href="#services" class="sitter-tab-link">Services</a>
                                <a href="#reviews" class="sitter-tab-link">Reviews</a>
                            </div>



                            <div class="card card-padding" id="about">
                                <div class="flex-row justify-between mb-2">
                                    <h3 class="font-bold text-lg">About <%= sitter.getName()%></h3>
                                </div>

                                <p class="text-body mb-2" style="line-height: 1.6; white-space: pre-wrap;"><%= displayBio%></p>

                                <h4 class="text-xs font-bold text-muted" style="text-transform: uppercase; letter-spacing: 0.05em; margin-bottom: 0.75rem;">Skills & Attributes</h4>
                                <div class="flex-row wrap">
                                    <%
                                        if (rawSkills != null && !rawSkills.trim().isEmpty()) {
                                            String[] skills = rawSkills.split(",");
                                            String[] colors = {"tag-blue", "tag-green", "tag-orange", "tag-gray"};
                                            int colorIndex = 0;

                                            for (String skill : skills) {
                                                String tagColor = colors[colorIndex % colors.length];
                                                colorIndex++;
                                    %>
                                    <span class="attribute-tag <%= tagColor%>"><span class="material-symbols-outlined icon-sm">check</span> <%= skill.trim()%></span>
                                    <%      }
                                    } else {
                                    %>
                                    <p class="text-sm text-muted">No specific skills listed.</p>
                                    <%  } %>
                                </div>
                            </div>

                            <!--                            <div class="card card-padding">
                                                            <h3 class="font-bold text-lg mb-2">Gallery</h3>
                                                            <div class="sitter-gallery" style="display: grid; grid-template-columns: repeat(auto-fill, minmax(140px, 1fr)); gap: 1rem; align-items: stretch;">
                            <%
                                if (rawGallery != null && !rawGallery.trim().isEmpty()) {
                                    String[] images = rawGallery.split(",");
                                    for (String imgName : images) {
                                        if (imgName == null || imgName.trim().isEmpty()) {
                                            continue;
                                        }
                                        // Route through your ImageServlet
                                        String imgUrl = request.getContextPath() + "/images/Gallery/" + imgName.trim();
                            %>
                            <a href="<%= imgUrl%>" target="_blank" class="gallery-image-wrapper" style="display: block; aspect-ratio: 1 / 1; overflow: hidden; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.05); transition: transform 0.2s;" onmouseover="this.style.transform = 'scale(1.03)'" onmouseout="this.style.transform = 'scale(1)'">
                                <img src="<%= imgUrl%>" alt="Gallery Photo" style="width: 100%; height: 100%; object-fit: cover;">
                            </a>
                            <%      }
                            } else {
                            %>
                            <p class="text-sm text-muted" style="grid-column: 1 / -1;">This sitter hasn't uploaded any gallery photos yet.</p>
                            <%  } %>
                        </div>
                    </div>-->
                        </div>



                        <div style="display: flex; flex-direction: column; gap: 1.5rem; position: static !important;">

                            <div class="sitter-sticky-widget" style="border: 2px solid var(--color-primary); box-shadow: 0 10px 15px -3px rgba(0,0,0,0.1); margin-top: 100px">
                                <div class="card-padding" style="text-align: center; height: 150px">
                                    <h3 class="font-bold text-xl" style="margin-bottom : 30px">Ready to Book?</h3>
                                    <!--<p class="text-sm text-muted mb-4">Head back to the booking page to select your dates.</p>-->

                                    <button onclick="history.back()" class="btn btn-block" style="background-color: var(--color-primary); color: white; padding: 1rem; font-size: 1.1rem; display: flex; justify-content: center; gap: 8px;">
                                        <span class="material-symbols-outlined">arrow_back</span> Go Back to Booking
                                    </button>
                                </div>
                            </div>

                            <div class="flex-row align-start gap-4 p-5 card" style="background-color: #f0fdf4; border: 3px solid #bbf7d0; padding: 15px">
                                <div>
                                    <p class="font-bold text-xs mb-1" style="color: #166534;">PawStay Guarantee <span class="material-symbols-outlined icon-md" style="color: #16a34a;">shield_lock</span></p>
                                    <p class="text-xs" style="color: #15803d;">Every booking made on PawStay is covered by premium pet insurance and 24/7 emergency support.</p>
                                </div>
                            </div>
                        </div>

                    </div>
                </div>

                <div class="flex-col gap-4 mt-4">

                    <div class="card card-padding"  style="margin-bottom : 40px">
                        <h3 class="font-bold text-lg mb-2">Gallery</h3>
                        <div class="sitter-gallery" style="display: grid; grid-template-columns: repeat(auto-fill, minmax(140px, 1fr)); gap: 1rem; align-items: stretch;">
                            <%
                                if (rawGallery != null && !rawGallery.trim().isEmpty()) {
                                    String[] images = rawGallery.split(",");
                                    for (String imgName : images) {
                                        if (imgName == null || imgName.trim().isEmpty()) {
                                            continue;
                                        }
                                        // Route through your ImageServlet
                                        String imgUrl = request.getContextPath() + "/images/Gallery/" + imgName.trim();
                            %>
                            <a href="<%= imgUrl%>" target="_blank" class="gallery-image-wrapper" style="display: block; aspect-ratio: 1 / 1; overflow: hidden; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.05); transition: transform 0.2s;" onmouseover="this.style.transform = 'scale(1.03)'" onmouseout="this.style.transform = 'scale(1)'">
                                <img src="<%= imgUrl%>" alt="Gallery Photo" style="width: 100%; height: 100%; object-fit: cover;">
                            </a>
                            <%      }
                            } else {
                            %>
                            <p class="text-sm text-muted" style="grid-column: 1 / -1;">This sitter hasn't uploaded any gallery photos yet.</p>
                            <%  } %>
                        </div>
                    </div>
                        
                    <!--Services Card-->
                    <div class="card card-padding" id="services"  style="margin-bottom : 40px">
                        <div class="flex-row justify-between mb-4">
                            <h3 class="font-bold text-lg">Available Services</h3>
                        </div>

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
                        <p class="text-muted text-sm text-center" style="padding: 2rem 0;">This sitter doesn't have any active services right now.</p>
                        <% } else { %>

                        <div style="display: grid; grid-template-columns: repeat(5, 1fr); gap: 1rem; overflow-x: auto;">
                            <%
                                for (serviceListing listing : myListings) {
                                    if (!"Approved".equals(listing.getStatus())) {
                                        continue;
                                    }
                                    String rawServices = listing.getServices();
                                    String cleanServices = rawServices != null ? rawServices.replaceAll("[\\[\\]\"]", "").replace(",", ", ") : "None";
                            %>

                            <div class="sitter-service-item flex-col" style="border: 1px solid var(--border-color); border-radius: 8px; padding: 1.5rem 1rem; background-color: var(--bg-body); text-align: center; justify-content: space-between; height: 100%;">
                                <div class="flex-col gap-2 align-center">
                                    <div style="width: 48px; height: 48px; background: #f1f5f9; border-radius: 50%; display: flex; align-items: center; justify-content: center; color: var(--color-primary); margin-bottom: 0.5rem;">
                                        <span class="material-symbols-outlined">pets</span>
                                    </div>
                                    <p class="text-xs text-muted font-bold" style="text-transform: uppercase;">Service Type</p>
                                    <p class="text-md font-bold" style="color: var(--text-main);"><%= cleanServices%></p>

                                    <div style="margin-top: 0.5rem; flex-grow: 1;">
                                        <p class="text-xs" style="color: var(--text-muted); line-height: 1.5; display: -webkit-box; -webkit-line-clamp: 3; -webkit-box-orient: vertical; overflow: hidden;">
                                            <%= listing.getBio()%>
                                        </p>
                                    </div>
                                </div>

                                <div class="flex-col mt-4" style="align-items: center; border-top: 1px dashed var(--border-color); padding-top: 1rem;">
                                    <p class="text-xs text-muted font-bold" style="text-transform: uppercase; margin-bottom: 0.25rem;">Base Price</p>
                                    <span class="block font-bold" style="color: var(--color-primary); font-size: 1.5rem;">RM <%= String.format("%.2f", listing.getPricePerDay())%></span>
                                    <span class="text-xs text-muted mt-1">per day</span>
                                </div>
                            </div>
                            <% } %>
                        </div>
                        <% } %>
                    </div>

                    <div class="card" id="reviews" style="border: 1px solid var(--border-color); border-radius: 12px; overflow: hidden; box-shadow: 0 2px 4px rgba(0,0,0,0.02);">
                        <div class="flex-row justify-between align-center" style="padding: 1.5rem; background-color: var(--bg-body); border-bottom: 1px solid var(--border-color);">
                            <div class="flex-col">
                                <div class="flex-row align-center gap-2 mb-1">
                                    <span class="material-symbols-outlined text-muted">reviews</span>
                                    <h3 class="font-bold text-lg" style="margin: 0; color: var(--text-main);">Recent Feedback</h3>
                                </div>

                                <% if (myReviews != null && !myReviews.isEmpty()) {%>
                                <div class="flex-row align-center gap-1">
                                    <span class="material-symbols-outlined" style="color: #f59e0b; font-size: 18px; font-variation-settings: 'FILL' 1;">star</span>
                                    <span class="font-bold text-md" style="color: var(--text-main);"><%= String.format("%.1f", averageRating)%></span>
                                    <span class="text-xs text-muted ml-1">(<%= myReviews.size()%> total reviews)</span>
                                </div>
                                <% } else { %>
                                <span class="text-xs text-muted mt-1">No ratings yet</span>
                                <% } %>
                            </div>

                            <select id="reviewFilter" onchange="filterDashboardReviews()" style="padding: 0.4rem 0.8rem; border-radius: 6px; border: 1px solid var(--border-color); background: white; font-family: inherit; font-size: 0.85rem; font-weight: 600; cursor: pointer; outline: none; color: var(--text-main);">
                                <option value="All">All Services</option>
                                <option value="Boarding">Boarding</option>
                                <option value="House Sitting">House Sitting</option>
                                <option value="Dog Walking">Dog Walking</option>
                                <option value="Pet Daycare">Pet Daycare</option>
                                <option value="Grooming">Grooming</option>
                            </select>
                        </div>

                        <div class="horizontal-slider" style="overflow-x: auto; padding: 1.5rem; background: white; white-space: nowrap; -webkit-overflow-scrolling: touch;">
                            <div class="flex-row gap-3" id="dashboard-review-list" style="display: flex; width: max-content;">

                                <% if (myReviews == null || myReviews.isEmpty()) { %>
                                <div class="text-center py-4" style="border: 1px dashed var(--border-color); border-radius: 8px; background: #f8fafc; min-width: 100%;">
                                    <span class="material-symbols-outlined text-muted" style="font-size: 2rem;">speaker_notes_off</span>
                                    <p class="text-sm font-bold text-muted mt-2">No reviews received yet.</p>
                                </div>
                                <% } else {
                                    for (Review r : myReviews) {
                                        String rawService = r.getServiceName();
                                        String safeServiceName = "General";
                                        if (rawService != null) {
                                            safeServiceName = rawService.replaceAll("[\\[\\]\"]", "").replace(",", ", ");
                                        }
                                %>

                                <div class="review-card flex-col" data-service="<%= safeServiceName%>" style="border: 1px solid var(--border-color); padding: 1.5rem; border-radius: 12px; box-shadow: 0 1px 3px rgba(0,0,0,0.04); min-width: 320px; max-width: 350px; white-space: normal; background: #fff;">
                                    <div class="flex-row justify-between align-start mb-3">
                                        <div>
                                            <span class="font-bold text-md block" style="color: var(--text-main);"><%= r.getAuthorName()%></span>
                                            <span class="text-xs font-bold mt-1 block" style="color: var(--color-primary); background: #f0fdfa; padding: 0.2rem 0.5rem; border-radius: 4px; display: inline-block;">
                                                <%= safeServiceName%>
                                            </span>
                                        </div>

                                        <div class="flex-row gap-1">
                                            <% for (int star = 0; star < r.getRating(); star++) { %>
                                            <span class="material-symbols-outlined" style="color: #f59e0b; font-size: 16px; font-variation-settings: 'FILL' 1;">star</span>
                                            <% } %>
                                            <% for (int emptyStar = r.getRating(); emptyStar < 5; emptyStar++) { %>
                                            <span class="material-symbols-outlined" style="color: #cbd5e1; font-size: 16px;">star</span>
                                            <% }%>
                                        </div>
                                    </div>
                                    <p class="text-sm" style="color: #475569; line-height: 1.5; margin: 0; font-style: italic; flex-grow: 1;">
                                        "<%= r.getText()%>"
                                    </p>
                                    <span class="text-xs text-muted mt-3 block" style="text-align: right; border-top: 1px solid var(--border-color); padding-top: 0.5rem;">
                                        <%= r.getCreatedAt().toString().substring(0, 10)%>
                                    </span>
                                </div>
                                <%      }
                                    }
                                %>
                            </div>
                        </div>
                    </div>

                </div>
            </main>
        </div>

        <jsp:include page="footer.jsp" />  

        <script>
            function filterDashboardReviews() {
                const selectedService = document.getElementById("reviewFilter").value.toLowerCase();
                const reviews = document.querySelectorAll(".review-card");

                reviews.forEach(review => {
                    const reviewService = review.getAttribute("data-service").toLowerCase();
                    if (selectedService === "all" ||
                            reviewService.includes(selectedService) ||
                            selectedService.includes(reviewService)) {
                        review.style.display = "flex"; // Updated from block to flex for vertical layout within card
                    } else {
                        review.style.display = "none";
                    }
                });
            }

        </script>
    </body>
</html>