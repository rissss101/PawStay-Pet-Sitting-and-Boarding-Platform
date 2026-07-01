<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User, model.Address" %>
<%@ page import="dao.AddressDAO, dao.UserDAO" %>
<%@ page import="dao.serviceListingDAO, model.serviceListing" %>
<%@ page import="dao.BookingDAO" %>
<%@ page import="model.Booking" %>
<%@ page import="dao.ReviewDAO" %>
<%@ page import="model.Review" %>
<%@ page import="model.SitterPublicProfile" %>
<%@ page import="java.util.List" %>
<%
    // ==========================================
    // PREVENT BROWSER CACHING (SECURITY FIX)
    // ==========================================
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate"); // HTTP 1.1
    response.setHeader("Pragma", "no-cache"); // HTTP 1.0
    response.setDateHeader("Expires", 0); // Proxies

    // 1. Session Check
    User user = (User) session.getAttribute("user");
    if (user == null || !"SITTER".equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    // 2. Fetch Additional Data (Address only)
    AddressDAO addressDAO = new AddressDAO();
    Address address = addressDAO.getAddressByUserId(user.getUserId());
    String location = (address != null && address.getCity() != null) ? address.getCity() : "Location Not Set";

    // 3. NEW: Fetch the Sitter's Service Listing
    serviceListingDAO listingDAO = new serviceListingDAO();
    List<serviceListing> myListings = listingDAO.getAllListingsBySitterId(user.getUserId());

    BookingDAO dashboardBookingDAO = new BookingDAO();
    //To make pending request and unpaid booking expired after 24h
    dashboardBookingDAO.expireOldPendingBookings();
    dashboardBookingDAO.cancelUnpaidBookings();
    List<Booking> sitterBookings = dashboardBookingDAO.getBookingsForSitter(user.getUserId());

    // 4. Fetch Reviews & Calculate Average
    ReviewDAO dashboardReviewDAO = new ReviewDAO();
    List<Review> myReviews = dashboardReviewDAO.getPublicReviewsForSitter(user.getUserId());

    double averageRating = 0.0;
    if (myReviews != null && !myReviews.isEmpty()) {
        double totalStars = 0;
        for (Review r : myReviews) {
            totalStars += r.getRating();
        }
        averageRating = totalStars / myReviews.size();
    }

    // 5. Fetch the currently blocked dates when the page loads using UserDAO
    UserDAO userDAO = new UserDAO();
    List<String> blockedDates = userDAO.getUnavailableDates(user.getUserId());

    //6. Fetch the sitter acceptance rate
    int acceptanceRate = dashboardBookingDAO.getSitterAcceptanceRate(user.getUserId());

    // 7. Fetch Public Profile Data
    SitterPublicProfile publicProfile = new SitterPublicProfile();
    try (java.sql.Connection conn = util.DBConnection.getConnection()) {
        String sql = "SELECT bio, skills, galleryImages FROM sitter_public_profile WHERE sitterId = ?";
        try (java.sql.PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, user.getUserId());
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
            : "Welcome to PawStay! Click 'Edit Profile' to write your bio.";

    String rawSkills = publicProfile.getSkills();
    String rawGallery = publicProfile.getGalleryImages();
%>

<!DOCTYPE html>
<html class="light" lang="en">
    <head>
        <meta charset="utf-8"/>
        <meta content="width=device-width, initial-scale=1.0" name="viewport"/>
        <title>PawStay - <%= user.getName()%></title>

        <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;700;800&amp;family=Noto+Sans:wght@400;500;700&amp;display=swap" rel="stylesheet"/>
        <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&amp;display=swap" rel="stylesheet"/>

        <link rel="stylesheet" href="<%= request.getContextPath()%>/style.css">
        <style>
            /* Utility to hide the ugly native scrollbar while keeping functionality */
            .no-scrollbar::-webkit-scrollbar {
                display: none;
            }
            .no-scrollbar {
                -ms-overflow-style: none;  /* IE and Edge */
                scrollbar-width: none;  /* Firefox */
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
                                <div class="sitter-avatar-img" style="background-image: url('<%= request.getContextPath()%>/images/<%= user.getProfileImage()%>');"></div>
                                <div class="sitter-verified-icon">
                                    <span class="material-symbols-outlined icon-sm">verified</span>
                                </div>
                            </div>

                            <div class="sitter-info-block" style="padding-bottom: 0.5rem; margin-top: 5rem;">
                                <h1 class="sitter-name"><%= user.getName()%></h1>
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

                <%
                    // 1. Instantiate DAOs
                    dao.WalletDAO walletDAO = new dao.WalletDAO();

                    // 2. Fetch the REAL Withdrawable Balance
                    double availableBalance = userDAO.getWalletBalance(user.getUserId());

                    // 3. Fetch the All-Time Stats (No Java loops required!)
                    double[] stats = walletDAO.getSitterAllTimeStats(user.getUserId());
                    int completedJobs = (int) stats[0];
                    double allTimeEarnings = stats[1];
                %>

                <div class="card mb-5" style="margin-bottom: 2rem; border: 1px solid var(--border-color); border-radius: 12px; overflow: hidden; background-color: var(--bg-body);">

                    <div class="widget-primary-header" style="border-radius: 0; display: flex; justify-content: space-between; align-items: center;">
                        <div>
                            <span class="text-sm block mt-1" style="opacity: 0.9;">Available Balance</span>
                            <span class="text-3xl font-bold" style="color: #ffffff !important; font-weight: 700; font-size: 1.5rem; text-shadow: 0 1px 3px rgba(0,0,0,0.2);">
                                RM <%= String.format("%.2f", availableBalance)%>
                            </span>
                        </div>

                        <div>
                            <% if (availableBalance > 0) {%>
                            <a href="<%= request.getContextPath()%>/sitter_cashout.jsp" style="background-color: #ffffff; color: #0d9488; padding: 8px 16px; border-radius: 6px; font-weight: bold; text-decoration: none; font-size: 0.9rem; box-shadow: 0 2px 4px rgba(0,0,0,0.1);">
                                Withdraw Funds
                            </a>
                            <% } else { %>
                            <span class="material-symbols-outlined icon-lg" style="opacity: 0.8; font-size: 2.5rem; color: white;">account_balance_wallet</span>
                            <% }%>
                        </div>
                    </div>

                    <div class="card-padding" style="background-color: white;">
                        <div class="form-group" style="margin-bottom: 0; display: flex; justify-content: space-between; align-items: center;">
                            <div>
                                <label class="form-label text-xs text-muted" style="text-transform: uppercase; letter-spacing: 0.05em;">Milestone Activity</label>
                                <div class="status-badge" style="display: inline-flex; align-items: center; margin-top: 4px;">
                                    <span class="material-symbols-outlined icon-sm" style="margin-right: 5px;">verified</span> 
                                    <%= completedJobs%> Jobs Completed
                                </div>
                            </div>

                            <div style="text-align: right;">
                                <label class="form-label text-xs text-muted" style="text-transform: uppercase; letter-spacing: 0.05em;">All-Time Earnings</label>
                                <div style="font-weight: 600; color: #4b5563; margin-top: 4px;">
                                    RM <%= String.format("%.2f", allTimeEarnings)%>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <%
                    String rateColor = "var(--color-success)"; // Green
                    String rateIcon = "trending_up";
                    if (acceptanceRate < 80 && acceptanceRate >= 50) {
                        rateColor = "#d97706"; // Amber/Orange warning
                        rateIcon = "warning";
                    } else if (acceptanceRate < 50) {
                        rateColor = "var(--color-danger)"; // Red penalty
                        rateIcon = "trending_down";
                    }
                %>
                <div class="form-group" style="margin-top: 1.5rem; margin-bottom: 0; padding-top: 1.5rem; border-top: 1px dashed var(--border-color);">
                    <label class="form-label text-xs text-muted" style="text-transform: uppercase; letter-spacing: 0.05em;">Account Health</label>
                    <div style="display: flex; justify-content: space-between; align-items: center;">
                        <div>
                            <span class="text-2xl font-bold" style="color: <%= rateColor%>;"><%= acceptanceRate%>%</span>
                            <span class="text-sm font-bold text-muted ml-1">Acceptance Rate</span>
                        </div>
                        <div style="background-color: <%= rateColor%>; color: white; width: 40px; height: 40px; border-radius: 50%; display: flex; align-items: center; justify-content: center; opacity: 0.9;">
                            <span class="material-symbols-outlined icon-sm"><%= rateIcon%></span>
                        </div>
                    </div>
                    <% if (acceptanceRate < 80) { %>
                    <p class="text-xs mt-2" style="color: var(--color-danger); font-weight: 700;">
                        <span class="material-symbols-outlined" style="font-size: 14px; vertical-align: middle;">error</span> 
                        Warning: Letting requests expire lowers your score.
                    </p>
                    <% } else { %>
                    <p class="text-xs text-muted mt-2">Excellent! Replying to requests quickly keeps your score high.</p>
                    <% }%>
                </div>

                <div class="layout-sidebar mt-4">
                    <div class="flex-col gap-2">
                        <div class="sitter-tabs">
                            <a href="#about" class="sitter-tab-link active">About</a>
                            <a href="#services" class="sitter-tab-link">Services &amp; Rates</a>
                            <a href="#reviews" class="sitter-tab-link">Reviews</a>
                        </div>

                        <div class="card card-padding" id="about">
                            <div class="flex-row justify-between mb-2">
                                <h3 class="font-bold text-lg">About <%= user.getName()%></h3>
                                <a href="<%= request.getContextPath()%>/manage_profile.jsp" class="btn btn-sm" style="background-color: #f1f5f9; color: #475569;">
                                    <span class="material-symbols-outlined icon-sm">edit</span> Edit Profile
                                </a>
                            </div>
                            <p class="text-body mb-4" style="line-height: 1.6; white-space: pre-wrap;"><%= displayBio%></p>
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
                                <p class="text-sm text-muted">No skills added yet.</p>
                                <%  }%>
                            </div>
                        </div>
                        <div class="card card-padding" style="overflow: hidden; max-width: 800px; height: 340px">
                            <div class="flex-row justify-between align-center mb-2">
                                <h3 class="font-bold text-lg" style="margin:0;">Gallery</h3>
                                <div class="flex-row gap-1">
                                    <button type="button" onclick="scrollGallery(-1)" class="btn btn-outline" style="padding: 0.25rem 0.5rem; border-radius: 50%;">
                                        <span class="material-symbols-outlined icon-sm">chevron_left</span>
                                    </button>
                                    <button type="button" onclick="scrollGallery(1)" class="btn btn-outline" style="padding: 0.25rem 0.5rem; border-radius: 50%;">
                                        <span class="material-symbols-outlined icon-sm">chevron_right</span>
                                    </button>
                                </div>
                            </div>

                            <div id="gallery-carousel" style="display: flex; overflow-x: auto; scroll-behavior: smooth; gap: 1rem; padding-bottom: 0.5rem; scroll-snap-type: x mandatory; width: 100%;margin-top: 45px" class="no-scrollbar">
                                <%
                                    if (rawGallery != null && !rawGallery.trim().isEmpty()) {
                                        String[] images = rawGallery.split(",");
                                        int imageCount = 0;

                                        for (String imgName : images) {
                                            if (imgName == null || imgName.trim().isEmpty()) {
                                                continue;
                                            }
                                            if (imageCount >= 10) {
                                                break;
                                            }
                                            String imgUrl = request.getContextPath() + "/images/Gallery/" + imgName.trim();
                                %>
                                <a href="<%= imgUrl%>" target="_blank" class="gallery-slide" style="flex: 0 0 auto; width: 180px; height: 180px; scroll-snap-align: start; overflow: hidden; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.05); transition: transform 0.2s;" onmouseover="this.style.transform = 'scale(1.03)'" onmouseout="this.style.transform = 'scale(1)'">
                                    <img src="<%= imgUrl%>" alt="Gallery Photo" style="width: 100%; height: 100%; object-fit: cover;">
                                </a>
                                <%
                                            imageCount++;
                                        }
                                    }
                                %>
                                <a href="<%= request.getContextPath()%>/manage_profile.jsp" class="gallery-slide" style="flex: 0 0 auto; width: 180px; height: 180px; scroll-snap-align: start; text-decoration: none; color: inherit;">
                                    <div style="background-color: var(--bg-body); width: 100%; height: 100%; display: flex; align-items: center; justify-content: center; border: 2px dashed var(--border-color); cursor: pointer; border-radius: 8px; transition: background-color 0.2s;" onmouseover="this.style.backgroundColor = '#f1f5f9'" onmouseout="this.style.backgroundColor = 'var(--bg-body)'">
                                        <div class="text-center">
                                            <span class="material-symbols-outlined icon-lg text-muted">add_photo_alternate</span>
                                            <p class="text-sm text-muted font-bold" style="margin-top: 5px;">Manage</p>
                                        </div>
                                    </div>
                                </a>
                            </div>
                        </div>
                    </div>

                    <div style="display: flex; flex-direction: column; gap: 1.5rem; position: static !important;">

                        <div class="sitter-sticky-widget" style="margin-top : 100px">
                            <div class="widget-primary-header">
                                <div>
                                    <span class="text-2xl font-bold">Manage</span>
                                    <span class="text-sm" style="opacity: 0.9;"> Calendar</span>
                                </div>
                                <span class="material-symbols-outlined icon-lg" style="opacity: 0.8;">calendar_month</span>
                            </div>
                            <div class="card-padding">
                                <div class="form-group" style="margin-bottom: 1.5rem;">
                                    <label class="form-label text-xs text-muted" style="text-transform: uppercase; letter-spacing: 0.05em;">Block New Date</label>
                                    <form id="blockDateForm" action="<%= request.getContextPath()%>/ManageCalendar" method="post" style="display: flex; flex-direction: column; gap: 10px;">
                                        <input type="hidden" name="action" value="add">
                                        <input type="date" id="selectedDateInput" name="blockedDate" required style="width: 100%; padding: 10px; border-radius: 6px; border: 1px solid var(--border-color); font-family: inherit;" min="<%= new java.sql.Date(System.currentTimeMillis())%>">
                                        <button type="button" onclick="openBlockModal()" class="btn btn-block" style="background-color: var(--color-primary); color: white; border-radius: 6px;">
                                            Block Date
                                        </button>
                                    </form>
                                </div>
                                <hr style="border-top: 1px dashed var(--border-color); margin: 1.5rem 0;">
                                <div class="form-group">
                                    <label class="form-label text-xs text-muted" style="text-transform: uppercase; letter-spacing: 0.05em;">Upcoming Blocked Dates</label>
                                    <% if (blockedDates == null || blockedDates.isEmpty()) { %>
                                    <div class="status-badge" style="background-color: rgba(0,0,0,0.02); color: var(--text-muted); justify-content: center; border: 1px dashed var(--border-color); padding: 10px;">
                                        No dates blocked.
                                    </div>
                                    <% } else { %>
                                    <div style="display: flex; flex-direction: column; gap: 8px; max-height: 200px; overflow-y: auto; padding-right: 4px;">
                                        <% for (String bDate : blockedDates) {%>
                                        <div style="display: flex; justify-content: space-between; align-items: center; padding: 10px 12px; border: 1px solid var(--border-color); border-radius: 6px; background-color: #f9fafb;">
                                            <span style="font-weight: 700; font-size: 0.9rem; color: var(--text-main);"><%= bDate%></span>
                                            <button type="button" onclick="openManageDateModal('<%= bDate%>')" style="background: none; border: none; color: var(--text-muted); cursor: pointer; display: flex; align-items: center; padding: 4px; transition: color 0.2s;" onmouseover="this.style.color = 'var(--color-primary)'" onmouseout="this.style.color = 'var(--text-muted)'" title="Manage Date">
                                                <span class="material-symbols-outlined icon-sm">edit</span>
                                            </button>
                                        </div>
                                        <% } %>
                                    </div>
                                    <% }%>
                                </div>
                                <p class="text-center text-xs text-muted mt-3">Pet owners cannot book you on your blocked dates.</p>
                            </div>
                        </div>

                        <div class="sitter-sticky-widget mt-4">
                            <div class="widget-primary-header">
                                <div>
                                    <span class="text-lg font-bold block">Active Roster</span>
                                    <span class="text-sm" style="opacity: 0.9;">Pets currently in your schedule</span>
                                </div>
                                <span class="material-symbols-outlined icon-lg" style="opacity: 0.8;">group</span>
                            </div>
                            <div class="card-padding">
                                <div class="flex-col gap-3">
                                    <%
                                        int displayCount = 0;
                                        boolean hasActive = false;
                                        if (sitterBookings != null) {
                                            for (Booking b : sitterBookings) {
                                                if (("Confirmed".equals(b.getStatus()) || "Pending Handoff".equals(b.getStatus()) || "In Progress".equals(b.getStatus())) && displayCount < 4) {
                                                    hasActive = true;
                                                    displayCount++;

                                                    String badgeStyle = "background: #ecfdf5; color: #059669;";
                                                    String badgeText = "Confirmed";
                                                    String icon = "event_available";

                                                    if ("Pending Handoff".equals(b.getStatus())) {
                                                        badgeStyle = "background-color: #fef3c7; color: #d97706;";
                                                        badgeText = "Drop-off";
                                                        icon = "front_hand";
                                                    } else if ("In Progress".equals(b.getStatus())) {
                                                        badgeStyle = "background-color: #eff6ff; color: #1d4ed8;";
                                                        badgeText = "In Progress";
                                                        icon = "sync";
                                                    }
                                    %>
                                    <div style="border: 1px solid var(--border-color); border-radius: 8px; padding: 0.75rem; background-color: var(--bg-body); display: flex; align-items: center; justify-content: space-between;">
                                        <div class="flex-row align-center gap-2">
                                            <div style="width: 35px; height: 35px; border-radius: 50%; background-color: var(--color-primary); color: white; display: flex; align-items: center; justify-content: center; font-weight: bold;">
                                                <%= b.getPetName().substring(0, 1).toUpperCase()%>
                                            </div>
                                            <div class="flex-col">
                                                <span class="font-bold text-sm"><%= b.getPetName()%></span>
                                                <span class="text-xs text-muted"><%= b.getOwnerName()%></span>
                                            </div>
                                        </div>
                                        <div class="text-right">
                                            <span class="badge text-xs font-bold" style="<%= badgeStyle%> padding: 0.3rem 0.5rem; border-radius: 6px; display: flex; align-items: center; gap: 4px;">
                                                <span class="material-symbols-outlined" style="font-size: 14px;"><%= icon%></span> <%= badgeText%>
                                            </span>
                                        </div>
                                    </div>
                                    <%
                                                }
                                            }
                                        }
                                        if (!hasActive) {
                                    %>
                                    <div class="text-center" style="padding: 1.5rem 0;">
                                        <span class="material-symbols-outlined text-muted mb-1" style="font-size: 2rem;">event_busy</span>
                                        <p class="text-sm text-muted font-bold">No active pets right now.</p>
                                    </div>
                                    <%  } else {%>
                                    <a href="<%= request.getContextPath()%>/BookingServlet" class="btn btn-outline btn-sm btn-block mt-2" style="text-align: center; text-decoration: none; border-radius: 6px;">
                                        Manage Full Roster
                                    </a>
                                    <%  }%>
                                </div>
                            </div>
                        </div>

                        <!--<div class="mt-4 flex-row align-start gap-2 p-4 card">
                            <span class="material-symbols-outlined icon-md text-primary">shield_lock</span>
                            <div>
                                <p class="font-bold text-xs mb-1">PawStay Guarantee</p>
                                <p class="text-xs text-muted">Your services are covered by premium insurance.</p>
                            </div>
                        </div>-->
                    </div>
                </div>

                <div class="flex-col gap-4" style="margin-top : 50px">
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

                    <div class="card" id="reviews" style="border: 1px solid var(--border-color); border-radius: 12px; overflow: hidden; box-shadow: 0 2px 4px rgba(0,0,0,0.02); margin-top: 5px ">
                        <div class="flex-row justify-between align-center" style="padding: 1.5rem; background-color: var(--bg-body); border-bottom: 1px solid var(--border-color);">
                            <div class="flex-col">
                                <div class="flex-row align-center gap-2 mb-1">
                                    <span class="material-symbols-outlined text-muted">reviews</span>
                                    <h3 class="font-bold text-lg" style="margin: 0; color: var(--text-main);">Recent Feedback</h3>
                                </div>
                                <% if (myReviews != null && !myReviews.isEmpty()) {%>
                                <div class="flex-row align-center gap-1 mt-1">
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

                        <div style="max-height: 400px; overflow-y: auto; padding: 1.5rem; background: white;">
                            <div class="flex-col gap-3" id="dashboard-review-list">
                                <% if (myReviews == null || myReviews.isEmpty()) { %>
                                <div class="text-center py-4" style="border: 1px dashed var(--border-color); border-radius: 8px; background: #f8fafc;">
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
                                <div class="review-card" data-service="<%= safeServiceName%>" style="border: 1px solid var(--border-color); padding: 1rem; border-radius: 8px; box-shadow: 0 1px 2px rgba(0,0,0,0.02);">
                                    <div class="flex-row justify-between align-start mb-2">
                                        <div>
                                            <span class="font-bold text-sm block" style="color: var(--text-main);"><%= r.getAuthorName()%></span><br>
                                            Service:  <span class="text-xs font-bold" style="color: var(--color-primary);"><%= safeServiceName%></span>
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
                                    <p class="text-sm" style="color: #475569; line-height: 1.4; margin: 0; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden; font-style: italic;">
                                        "<%= r.getText()%>"
                                    </p>
                                    <span class="text-xs text-muted mt-2 block" style="text-align: right;"><%= r.getCreatedAt().toString().substring(0, 10)%></span>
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

        <%-- Cashout Success Popup Modal --%>
        <% if ("cashout_success".equals(request.getParameter("msg"))) {%>
        <div id="cashoutSuccessModal" class="confirm-modal-overlay active">
            <div class="confirm-modal-content" style="border: 3px solid #10b981; padding: 2rem; border-radius: 16px; background: white; max-width: 400px; width: 90%; margin: auto; margin-top: 10vh;">
                <div style="text-align: center; margin-bottom: 1.5rem;">
                    <div style="margin-bottom: 1rem;">
                        <span class="material-symbols-outlined" style="font-size: 70px; color: #10b981;">check_circle</span>
                    </div>
                    <h2 class="font-bold" style="color: var(--text-main); font-size: 24px; margin-bottom: 0.5rem;">Withdrawal Successful!</h2>
                    <p class="text-sm text-muted" style="line-height: 1.6;">
                        Your funds have been securely transferred to your bank account. Your digital wallet has been updated.
                    </p>
                </div>

                <div class="flex-col gap-2">
                    <button type="button" onclick="closeCashoutModal()" class="btn btn-block font-bold" style="background-color: #10b981; color: white; padding: 1rem; border-radius: 8px;">
                        Awesome!
                    </button>
                </div>
            </div>
        </div>
        <% } %>
        
        <div id="confirmationModal" class="confirm-modal-overlay">
            <div class="confirm-modal-content" style="border: 3px solid var(--color-primary);">
                <div class="modal-icon-warning">
                    <span class="material-symbols-outlined" style="font-size: 70px;">event_busy</span>
                </div>
                <h2 id="modalDateDisplay" style="color: var(--color-primary);">[Date]</h2><br> 
                <p class="text-sm text-muted mb-4" style="line-height: 1.8;margin-bottom: 20px">
                    <strong class="font-bold text-xl mb-2" style="color: var(--text-main); font-size: 20px">Block this date?</strong><br>
                    Pet owners will not be able to book any of your services on this day.
                </p>
                <div class="flex-col gap-2">
                    <button type="button" onclick="submitBlockForm()" class="btn btn-block" style="background-color: var(--color-primary); color: white;">
                        Yes, Block Date
                    </button>
                    <button type="button" onclick="closeBlockModal()" class="btn btn-block btn-outline">
                        Cancel
                    </button>
                </div>
            </div>
        </div>

        <div id="manageDateModal" class="confirm-modal-overlay">
            <div class="confirm-modal-content" style="border: 3px solid var(--border-color); padding: 2rem; border-radius: 16px; background: white; max-width: 400px; width: 90%; margin: auto; margin-top: 10vh;">
                <div style="text-align: center; margin-bottom: 1.5rem;">
                    <h2 class="font-bold" style="color: var(--text-main); font-size: 22px; margin-bottom: 0.5rem;">Manage Blocked Date</h2>
                    <p class="text-sm text-muted" style="line-height: 1.6;">
                        Change this date, or remove the block entirely.
                    </p>
                </div>
                <form id="manageDateForm" action="<%= request.getContextPath()%>/ManageCalendar" method="post" class="flex-col gap-3">
                    <input type="hidden" name="action" id="manageActionInput" value="update">
                    <input type="hidden" name="originalDate" id="originalDateInput">
                    <div class="form-group" style="margin-bottom: 1.5rem; background: var(--bg-body); padding: 1rem; border-radius: 8px; border: 1px dashed var(--border-color);">
                        <label class="form-label text-xs text-muted" style="text-transform: uppercase; letter-spacing: 0.05em; margin-bottom: 0.5rem; text-align: center; display: block;">Blocked Date</label>
                        <input type="date" name="blockedDate" id="editExistingDateInput" class="form-control" style="font-weight: bold; font-size: 1.1rem; color: var(--text-main); text-align: center;" required>
                    </div>
                    <div class="flex-col gap-2">
                        <button type="button" onclick="submitManageForm(event, 'update')" class="btn btn-block" style="background-color: var(--color-primary); color: white;">
                            <span class="material-symbols-outlined icon-sm">save</span> Update Date
                        </button>
                        <button type="button" onclick="submitManageForm(event, 'remove')" class="btn btn-block" style="background-color: var(--color-danger-bg); color: var(--color-danger); border: 1px solid #fecaca;">
                            <span class="material-symbols-outlined icon-sm">delete</span> Unblock Date
                        </button>
                        <button type="button" onclick="closeManageDateModal()" class="btn btn-block btn-outline" style="margin-top: 0.5rem;">
                            Cancel
                        </button>
                    </div>
                </form>
            </div>
        </div>

        <div id="deleteConfirmModal" class="confirm-modal-overlay">
            <div class="confirm-modal-content" style="border: 3px solid var(--color-danger); padding: 2rem; border-radius: 16px; background: white; max-width: 400px; width: 90%; margin: auto; margin-top: 10vh;">
                <div style="text-align: center; margin-bottom: 1.5rem;">
                    <div style="margin-bottom: 1rem;">
                        <span class="material-symbols-outlined" style="font-size: 60px; color: var(--color-danger);">warning</span>
                    </div>
                    <h2 class="font-bold" style="color: var(--text-main); font-size: 22px; margin-bottom: 0.5rem;">Unblock this date?</h2>
                    <p class="text-sm text-muted" style="line-height: 1.6;">
                        Pet owners will be able to book you on this date again. This action cannot be undone.
                    </p>
                </div>
                <div class="flex-col gap-2">
                    <button type="button" onclick="executeDelete(event)" class="btn btn-block" style="background-color: var(--color-danger); color: white;">
                        Yes, Unblock Date
                    </button>
                    <button type="button" onclick="closeDeleteConfirmModal()" class="btn btn-block btn-outline">
                        Cancel
                    </button>
                </div>
            </div>
        </div>

        <script>
            function filterDashboardReviews() {
                const selectedService = document.getElementById("reviewFilter").value.toLowerCase();
                const reviews = document.querySelectorAll(".review-card");

                reviews.forEach(review => {
                    const reviewService = review.getAttribute("data-service").toLowerCase();

                    if (selectedService === "all" ||
                            reviewService.includes(selectedService) ||
                            selectedService.includes(reviewService)) {
                        review.style.display = "block";
                    } else {
                        review.style.display = "none";
                    }
                });
            }

            function openBlockModal() {
                const dateInput = document.getElementById('selectedDateInput').value;

                if (!dateInput) {
                    alert("Please select a date from the calendar first.");
                    return;
                }

                document.getElementById('modalDateDisplay').innerText = dateInput;
                document.getElementById('confirmationModal').classList.add('active');
            }

            function closeBlockModal() {
                document.getElementById('confirmationModal').classList.remove('active');
            }

            function submitBlockForm() {
                event.target.innerText = "Processing...";
                event.target.style.opacity = "0.7";
                document.getElementById('blockDateForm').submit();
            }

            function openManageDateModal(existingDate) {
                document.getElementById('originalDateInput').value = existingDate;
                document.getElementById('editExistingDateInput').value = existingDate;

                const today = new Date().toISOString().split('T')[0];
                document.getElementById('editExistingDateInput').setAttribute('min', today);
                document.getElementById('manageDateModal').classList.add('active');
            }

            function closeManageDateModal() {
                document.getElementById('manageDateModal').classList.remove('active');
            }

            function submitManageForm(event, actionType) {
                if (actionType === 'remove') {
                    closeManageDateModal();
                    document.getElementById('deleteConfirmModal').classList.add('active');
                    return;
                }

                document.getElementById('manageActionInput').value = actionType;
                const btn = event.currentTarget;
                btn.innerHTML = '<span class="material-symbols-outlined icon-sm">hourglass_empty</span> Processing...';
                btn.style.opacity = "0.7";
                btn.style.pointerEvents = "none";
                document.getElementById('manageDateForm').submit();
            }

            function executeDelete(event) {
                document.getElementById('manageActionInput').value = 'remove';
                const btn = event.currentTarget;
                btn.innerHTML = '<span class="material-symbols-outlined icon-sm">hourglass_empty</span> Removing...';
                btn.style.opacity = "0.7";
                btn.style.pointerEvents = "none";
                document.getElementById('manageDateForm').submit();
            }

            function scrollGallery(direction) {
                const carousel = document.getElementById('gallery-carousel');
                const slideWidth = carousel.querySelector('.gallery-slide').offsetWidth + 16;
                carousel.scrollBy({
                    left: direction * slideWidth,
                    behavior: 'smooth'
                });
            }
            
            function closeCashoutModal() {
            // 1. Hide the modal
            document.getElementById('cashoutSuccessModal').classList.remove('active');
            
            // 2. UX Trick: Remove '?msg=cashout_success' from the URL without reloading the page!
            // This prevents the popup from showing up again if the user simply refreshes their dashboard.
            const cleanUrl = window.location.protocol + "//" + window.location.host + window.location.pathname;
            window.history.replaceState({path: cleanUrl}, '', cleanUrl);
        }
        </script>
    </body>
</html>