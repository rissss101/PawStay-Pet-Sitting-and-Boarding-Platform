package controller; // Adjust to your actual package

import dao.serviceListingDAO;
import model.serviceListing;
import dao.AddressDAO;
import model.Address;
import model.User;
import util.GeocodingUtil;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/SearchListings")
public class SearchListingServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String contextPath = request.getContextPath();
        // 1. Session & Role Check
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null || !"OWNER".equals(user.getRole())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        // 2. Grab all parameters from the Search UI
        String serviceFilter = request.getParameter("serviceType");
        String locationText = request.getParameter("location");
        String radiusStr = request.getParameter("radius");
        String gpsLat = request.getParameter("gpsLat");
        String gpsLng = request.getParameter("gpsLng");

        // NEW: Grab the Date Filters
        String startDateStr = request.getParameter("startDate");
        String endDateStr = request.getParameter("endDate");

        // Default filter for service type
        if (serviceFilter == null || serviceFilter.trim().isEmpty()) {
            serviceFilter = "All";
        }

        // Default radius to 15km if missing
        int radius = 999;
        if (radiusStr != null && !radiusStr.isEmpty()) {
            try {
                radius = Integer.parseInt(radiusStr);
            } catch (NumberFormatException e) {
            }
        }

        // 3. Determine if the user is using Location Search
        double searchLat = 0.0;
        double searchLng = 0.0;
        boolean hasLocation = false;

        if (gpsLat != null && !gpsLat.isEmpty() && gpsLng != null && !gpsLng.isEmpty()) {
            // Scenario A: They clicked the GPS button
            searchLat = Double.parseDouble(gpsLat);
            searchLng = Double.parseDouble(gpsLng);
            hasLocation = true;
        } else if (locationText != null && !locationText.trim().isEmpty() && !locationText.equals("📍 Using Current Location")) {
            // Scenario B: They typed a city manually
            double[] coords = GeocodingUtil.getCoordinates(locationText);
            if (coords != null) {
                searchLat = coords[0];
                searchLng = coords[1];
                hasLocation = true;
            }
        } else {
            // SCENARIO C: Default to Owner's Profile Address
            System.out.println("\n=== SCENARIO C: INITIAL PAGE LOAD ===");

            dao.AddressDAO addressDAO = new dao.AddressDAO();
            model.Address ownerAddress = addressDAO.getAddressByUserId(user.getUserId());

            if (ownerAddress == null) {
                System.out.println("FAILED: This Owner account has no address saved in the database!");
            } else if (ownerAddress.getLatitude() == 0.0 || ownerAddress.getLongitude() == 0.0) {
                System.out.println("FAILED: Owner address found, but Latitude/Longitude are 0.0! (Please update your profile)");
            } else {
                searchLat = ownerAddress.getLatitude();
                searchLng = ownerAddress.getLongitude();
                hasLocation = true;

                System.out.println("SUCCESS! Found Owner coords -> Lat: " + searchLat + " | Lng: " + searchLng);
                request.setAttribute("locationMessage", "📍 Showing sitters near your registered address.");
            }
            System.out.println("=====================================\n");
        }

        // 4. Fetch the initial list from the database
        serviceListingDAO dao = new serviceListingDAO();
        List<serviceListing> baseListings;

        if (hasLocation) {
            baseListings = dao.getNearbySitters(searchLat, searchLng, radius);
            request.setAttribute("searchType", "location");
        } else {
            baseListings = dao.getApprovedListings();
            request.setAttribute("searchType", "all");
        }

        // 5. Apply the Service Type Filter 
        List<serviceListing> filteredListings = new ArrayList<>();

        if (serviceFilter != null && !serviceFilter.trim().isEmpty() && !"All".equalsIgnoreCase(serviceFilter)) {
            for (serviceListing listing : baseListings) {
                if (listing.getServices() != null && listing.getServices().contains(serviceFilter)) {
                    filteredListings.add(listing);
                }
            }
        } else {
            filteredListings = baseListings;
        }

        // ==========================================================
        // 6. NEW: Apply the Date Availability Gatekeeper Filter
        // ==========================================================
        List<serviceListing> finalAvailableListings = new ArrayList<>();
        boolean hasDates = (startDateStr != null && !startDateStr.trim().isEmpty()
                && endDateStr != null && !endDateStr.trim().isEmpty());

        if (hasDates) {
            dao.BookingDAO bookingDAO = new dao.BookingDAO();
            try {
                java.time.LocalDate start = java.time.LocalDate.parse(startDateStr);
                java.time.LocalDate end = java.time.LocalDate.parse(endDateStr);

                for (serviceListing listing : filteredListings) {
                    String serviceToCheck = serviceFilter;

                    // The matrix needs a specific service. If the user searched "All", 
                    // we test availability against the first service this specific sitter offers.
                    if ("All".equalsIgnoreCase(serviceFilter) && listing.getServices() != null) {
                        String cleanServices = listing.getServices().replaceAll("[\\[\\]\"]", "");
                        serviceToCheck = cleanServices.split(",")[0].trim();
                    }

                    // Ask the Gatekeeper matrix for this Sitter's Red Dates
                    List<String> blockedDates = bookingDAO.getDynamicBlockedDates(listing.getSitterId(), serviceToCheck);
                    boolean isAvailable = true;

                    // Loop through every day the Owner requested
                    java.time.LocalDate checkDate = start;
                    while (!checkDate.isAfter(end)) {
                        if (blockedDates.contains(checkDate.toString())) {
                            isAvailable = false; // Sitter is blocked on this specific day!
                            break;
                        }
                        checkDate = checkDate.plusDays(1);
                    }

                    // If they survived the loop without hitting a block, keep them!
                    if (isAvailable) {
                        finalAvailableListings.add(listing);
                    }
                }
            } catch (Exception e) {
                e.printStackTrace();
                finalAvailableListings = filteredListings; // Fallback if dates are formatted weirdly
            }
        } else {
            finalAvailableListings = filteredListings; // Keep everyone if no dates were selected
        }

        // 7. Attach data and forward to the JSP View
        request.setAttribute("listings", finalAvailableListings);
        request.setAttribute("currentFilter", serviceFilter);

        // Pass the dates back to the JSP so the inputs don't erase when the page reloads
        request.setAttribute("searchStart", startDateStr);
        request.setAttribute("searchEnd", endDateStr);
        request.setAttribute("currentFilter", serviceFilter);
        request.setAttribute("searchLocation", locationText != null ? locationText : "");

        request.getRequestDispatcher("/searchListings.jsp").forward(request, response);
    }
}
