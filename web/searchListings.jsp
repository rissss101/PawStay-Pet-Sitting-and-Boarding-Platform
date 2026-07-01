<%@page import="model.Review"%>
<%@page import="dao.ReviewDAO"%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User" %>
<%@ page import="model.serviceListing" %>
<%@ page import="dao.serviceListingDAO" %>
<%@ page import="java.util.List" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"OWNER".equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    // Retrieve the filtered list passed from the Servlet
    List<serviceListing> listings = (List<serviceListing>) request.getAttribute("listings");
    String currentFilter = (String) request.getAttribute("currentFilter");
    if (currentFilter == null) {
        currentFilter = "All";
    }

    // Fetch Dynamic Data
    serviceListingDAO listingDAO = new serviceListingDAO();
    List<serviceListing> topSitters = listingDAO.getApprovedListings(); // Fetches sitters for the grid

    ReviewDAO reviewDAO = new ReviewDAO();
%>
<!DOCTYPE html>
<html class="light" lang="en">
    <head>
        <meta charset="utf-8"/>
        <meta content="width=device-width, initial-scale=1.0" name="viewport"/>
        <title>Find a Pet Sitter - PawStay</title>

        <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;700;800&family=Noto+Sans:wght@400;500;700&display=swap" rel="stylesheet"/>
        <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&display=swap" rel="stylesheet"/>
        <link rel="stylesheet" href="<%= request.getContextPath()%>/style.css">

        <style>
            /* Responsive Grid for Sitter Cards */
            /* Responsive Grid for exactly 3 cards per row */
            .sitter-grid {
                display: grid;
                grid-template-columns: repeat(3, 1fr); /* Forces 3 equal columns */
                gap: 1.5rem;
                margin-top: 1.5rem;
            }

            /* Tablet view */
            @media (max-width: 992px) {
                .sitter-grid {
                    grid-template-columns: repeat(2, 1fr);
                }
            }

            /* Mobile view */
            @media (max-width: 600px) {
                .sitter-grid {
                    grid-template-columns: 1fr;
                }
            }

            .filter-bar {
                background-color: var(--bg-body);
                padding: 1rem 1.5rem;
                border-radius: 8px;
                border: 1px solid var(--border-color);
                display: flex;
                justify-content: space-between;
                align-items: center;
                flex-wrap: wrap;
                gap: 1rem;
            }

            .form-select {
                padding: 0.6rem 1rem;
                border: 1px solid var(--border-color);
                border-radius: 6px;
                font-family: inherit;
                outline: none;
            }

            .search-pill-container {
                background: white;
                border-radius: 50px;
                box-shadow: 0 10px 25px -5px rgba(0, 0, 0, 0.1), 0 8px 10px -6px rgba(0, 0, 0, 0.05);
                display: flex;
                align-items: center;
                padding: 0.5rem 0.5rem 0.5rem 1.5rem;
                border: 1px solid var(--border-color);
                margin-bottom: 2.5rem;
                flex-wrap: wrap;
            }

            .search-pill-field {
                display: flex;
                flex-direction: column;
                justify-content: center;
                padding: 0.5rem 1rem;
                border-right: 1px solid var(--border-color);
                flex: 1;
                min-width: 140px;
                position: relative;
                border-radius: 30px;
                transition: background 0.2s ease;
            }

            .search-pill-field:hover {
                background: rgba(0, 0, 0, 0.03);
            }

            /* Remove border from the last input field before the buttons */
            .search-pill-field:nth-last-of-type(2) {
                border-right: none;
            }

            .search-pill-field label {
                font-size: 0.7rem;
                font-weight: 800;
                text-transform: uppercase;
                color: var(--text-main);
                margin-bottom: 2px;
                letter-spacing: 0.5px;
            }

            .search-pill-field input,
            .search-pill-field select {
                border: none;
                background: transparent;
                font-size: 0.95rem;
                font-weight: 500;
                color: var(--text-muted);
                outline: none;
                padding: 0;
                width: 100%;
                cursor: pointer;
                font-family: inherit;
            }

            .search-pill-field input:focus,
            .search-pill-field select:focus {
                color: var(--text-main);
            }

            .search-pill-actions {
                display: flex;
                gap: 8px;
                padding-left: 10px;
            }

            .btn-pill-search {
                background-color: var(--color-primary);
                color: white;
                border: none;
                border-radius: 50px;
                padding: 12px 24px;
                font-weight: bold;
                font-size: 1rem;
                cursor: pointer;
                transition: transform 0.2s ease, box-shadow 0.2s ease;
                display: flex;
                align-items: center;
                gap: 8px;
            }

            .btn-pill-search:hover {
                transform: translateY(-2px);
                box-shadow: 0 4px 12px rgba(5, 150, 105, 0.3);
            }

            .btn-pill-gps {
                background-color: #f3f4f6;
                color: #4b5563;
                border: none;
                border-radius: 50px;
                width: 48px;
                height: 48px;
                display: flex;
                align-items: center;
                justify-content: center;
                cursor: pointer;
                transition: background 0.2s ease;
            }

            .btn-pill-gps:hover {
                background-color: #e5e7eb;
            }

            /* Mobile Responsive Stack */
            @media (max-width: 1024px) {
                .search-pill-container {
                    border-radius: 20px;
                    flex-direction: column;
                    padding: 1rem;
                    align-items: stretch;
                }
                .search-pill-field {
                    border-right: none;
                    border-bottom: 1px solid var(--border-color);
                    padding: 1rem 0.5rem;
                    border-radius: 0;
                }
                .search-pill-field:hover {
                    background: transparent;
                }
                .search-pill-field:nth-last-of-type(2) {
                    border-bottom: none;
                }
                .search-pill-actions {
                    padding-left: 0;
                    padding-top: 1rem;
                    justify-content: space-between;
                }
                .btn-pill-search {
                    flex: 1;
                    justify-content: center;
                }
            </style>
        </head>
        <body>
            <div class="page-wrapper">
                <jsp:include page="navbar.jsp" />

                <main class="container" style="max-width: 1300px;
                      margin: 0 auto;
                      width: 100%;
                      padding: 0 1rem;
                      margin-bottom: 20px">

                    <!--Filter Container-->
                    <div style="margin-bottom: 2rem ; margin-top: 3rem";>
                        <h2 class="font-bold text-lg" style="margin-bottom: 1rem;
                            color: var(--text-main);
                            display: flex;
                            align-items: center;
                            gap: 8px;">
                            <span class="material-symbols-outlined icon-md" style="color: var(--color-primary);">travel_explore</span>
                            Find the Perfect Pet Sitter
                        </h2>


                        <form action="<%= request.getContextPath()%>/SearchListings" method="GET" id="searchForm" class="search-pill-container">

                            <div class="search-pill-field">
                                <label>Service</label>
                                <select name="serviceType">
                                    <option value="All" <%= "All".equals(currentFilter) ? "selected" : ""%>>All Services</option>
                                    <option value="Boarding" <%= "Boarding".equals(currentFilter) ? "selected" : ""%>>Boarding</option>
                                    <option value="House Sitting" <%= "House Sitting".equals(currentFilter) ? "selected" : ""%>>House Sitting</option>
                                    <option value="Dog Walking" <%= "Dog Walking".equals(currentFilter) ? "selected" : ""%>>Dog Walking</option>
                                    <option value="Pet Daycare" <%= "Pet Daycare".equals(currentFilter) ? "selected" : ""%>>Pet Daycare</option>
                                    <option value="Grooming" <%= "Grooming".equals(currentFilter) ? "selected" : ""%>>Grooming</option>
                                </select>
                            </div>

                            <div class="search-pill-field" style="flex: 1.5;">
                                <label>Where</label>
                                <input type="text" name="location" id="locationInput" value="<%= request.getAttribute("searchLocation") != null ? request.getAttribute("searchLocation") : "" %>"placeholder="e.g., Subang Jaya">
                            </div>

                            <div class="search-pill-field">
                                <label>Drop-off</label>
                                <input type="date" name="startDate" id="filterStartDate" value="<%= request.getAttribute("searchStart") != null ? request.getAttribute("searchStart") : ""%>">
                            </div>

                            <div class="search-pill-field">
                                <label>Pick-up</label>
                                <input type="date" name="endDate" id="filterEndDate" value="<%= request.getAttribute("searchEnd") != null ? request.getAttribute("searchEnd") : ""%>">
                            </div>

                            <div class="search-pill-field">
                                <label>Distance</label>
                                <select name="radius">
                                    <option value="99999" selected>Any Distance</option>
                                    <option value="5">Within 5 km</option>
                                    <option value="15">Within 15 km</option>
                                    <option value="30">Within 30 km</option>
                                    <option value="50">Within 50 km</option>
                                </select>
                            </div>

                            <input type="hidden" name="gpsLat" id="gpsLat" value="">
                            <input type="hidden" name="gpsLng" id="gpsLng" value="">

                            <div class="search-pill-actions">
                                <button type="button" onclick="getLocation()" class="btn-pill-gps" title="Use My Device Location">
                                    <span class="material-symbols-outlined icon-sm">my_location</span>
                                </button>

                                <button type="submit" class="btn-pill-search">
                                    <span class="material-symbols-outlined">search</span>
                                    Search
                                </button>
                            </div>

                        </form>
                    </div>


                    <!--Sitter Listing Grid-->
                    <!-- UPDATED GRID MATH: minmax(350px, 1fr) forces the exact width seen in your picture -->
                    <div class="sitter-grid" style="display: grid;
                         grid-template-columns: repeat(3, 1fr);
                         gap: 1.5rem;
                         align-items: stretch;
                         width: 100%;">

                        <% if (listings == null || listings.isEmpty()) { %>
                        <div style="grid-column: 1 / -1;
                             text-align: center;
                             padding: 3rem 0;">
                            <span class="material-symbols-outlined icon-lg text-muted" style="font-size: 3rem;">search_off</span>
                            <h3 class="font-bold text-lg mt-2">No Sitters Found</h3>
                            <p class="text-muted">Try adjusting your service filter to see more options.</p>
                        </div>
                        <% } else {
                            for (serviceListing listing : listings) {

                                // ==========================================
                                // FETCH REAL RATINGS USING REVIEW DAO
                                // ==========================================
                                List<Review> sitterReviews = reviewDAO.getPublicReviewsForSitter(listing.getSitterId());
                                double avgRating = 0.0;
                                int reviewCount = sitterReviews != null ? sitterReviews.size() : 0;

                                if (reviewCount > 0) {
                                    double totalStars = 0;
                                    for (Review r : sitterReviews) {
                                        totalStars += r.getRating();
                                    }
                                    avgRating = totalStars / reviewCount;
                                }
                        %>

                        <!-- ORIGINAL LAYOUT WRAPPER -->
                        <div class="sitter-card card flex-col" style="border: 1px solid var(--border-color);
                             border-radius: 12px;
                             overflow: hidden;
                             background: var(--bg-body);
                             height: 100%;
                             display: flex;
                             flex-direction: column;">

                            <!-- NEW DASHBOARD DESIGN: Image Header -->
                            <div class="card-img-header" style="background-image: url('<%= (listing.getServiceImage() != null && !listing.getServiceImage().isEmpty())
                                    ? request.getContextPath() + "/images/" + listing.getServiceImage()
                                    : request.getContextPath() + "/assets/images/default_service.png"%>');">
                                <!-- DYNAMIC RATING BADGE -->
                                <div class="rating-badge">
                                    <span class="material-symbols-outlined icon-sm" style="color: #eab308;
                                          font-variation-settings: 'FILL' 1;">star</span>
                                    <% if (reviewCount > 0) {%>
                                    <%= String.format("%.1f", avgRating)%> (<%= reviewCount%>)
                                    <% } else { %>
                                    New
                                    <% }%>
                                </div>
                            </div>

                            <!-- NEW DASHBOARD DESIGN: Content -->
                            <div class="card-padding" style="flex: 1;
                                 display: flex;
                                 flex-direction: column;">
                                <div class="flex-row justify-between align-start">
                                    <div>
                                        <div class="flex-row gap-1">
                                            <h3 style="font-weight: 700;
                                                font-size: 1.2rem;"><%= listing.getServices()%></h3>
                                        </div>
                                        <div class="flex-row gap-1">
                                            <h3 style="font-weight: 700;
                                                font-size: 1rem;">By <%= listing.getSitterName()%></h3>
                                            <span class="material-symbols-outlined" style="color: var(--color-primary);
                                                  font-size: 18px;" title="Verified">verified</span>
                                        </div>
                                        <p class="text-xs text-muted">
                                            <%= listing.getCity() != null ? listing.getCity() : "Nearby"%> 

                                            <%= "location".equals(request.getAttribute("searchType")) ? "  •  " + listing.getDistance() + " km away" : ""%>
                                        </p>
                                    </div>
                                    <div class="text-right">
                                        <p style="font-weight: 700;
                                           color: var(--color-primary);
                                           font-size: 1.125rem;">RM <%= String.format("%.0f", listing.getPricePerDay())%></p>
                                        <p class="text-xs text-muted">per night</p>
                                    </div>
                                </div>
                                <div style="margin-top: 0.75rem;
                                     padding-top: 0.75rem;
                                     border-top: 1px solid var(--border-color);">
                                    <p style="font-size: 0.875rem;
                                       color: #4b5563;
                                       line-height: 1.4;
                                       display: -webkit-box;
                                       -webkit-line-clamp: 2;
                                       -webkit-box-orient: vertical;
                                       overflow: hidden;">
                                        <%= listing.getBio()%>
                                    </p>
                                </div>
                            </div>

                            <!-- ORIGINAL ACTION BUTTON -->
                            <div style="padding: 0 1.25rem 1.25rem 1.25rem;">
                                <a href="<%= request.getContextPath()%>/ViewProfile?id=<%= listing.getListingId()%>" class="btn btn-block" style="background-color: var(--color-primary);
                                   color: white;
                                   text-align: center;
                                   display: block;
                                   text-decoration: none;
                                   padding: 10px;
                                   border-radius: 8px;">
                                    View Full Profile
                                </a>
                            </div>

                        </div>
                        <%
                                } // End loop
                            }
                        %>
                    </div>
                </main>
            </div>
            <script>
                function getLocation() {
                    if (navigator.geolocation) {
                        // Change button icon to a loading spinner (optional UI touch)
                        document.getElementById("locationInput").placeholder = "Detecting location...";
                        document.getElementById("locationInput").value = "";

                        navigator.geolocation.getCurrentPosition(showPosition, showError);
                    } else {
                        alert("Geolocation is not supported by this browser.");
                    }
                }

                function showPosition(position) {
                    // Grab the exact coordinates from the user's phone/browser
                    document.getElementById("gpsLat").value = position.coords.latitude;
                    document.getElementById("gpsLng").value = position.coords.longitude;

                    // Show success in the text box
                    document.getElementById("locationInput").value = "📍 Using Current Location";

                    // Optional: Automatically submit the form once found!
                    // document.getElementById("searchForm").submit();
                }

                function showError(error) {
                    alert("Could not get location. Please type your city manually.");
                    document.getElementById("locationInput").placeholder = "e.g., Subang Jaya, Selangor";
                }
            </script>
            <jsp:include page="footer.jsp" />
        </body>
    </html>