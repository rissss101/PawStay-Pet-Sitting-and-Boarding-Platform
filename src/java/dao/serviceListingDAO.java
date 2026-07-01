package dao;

import model.serviceListing;
import model.Address;
import model.User;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import util.DBConnection;
import util.RecommendationEngine;
import java.util.Collections;
import java.util.Comparator;

public class serviceListingDAO {

    // 1. Sitter Submits Listing (Upgraded for Image)
    public boolean saveListing(serviceListing listing) {
        boolean isSuccess = false;

        String sql = "INSERT INTO servicelisting (sitterId, bio, services, pricePerDay, status, serviceDetails, serviceImage) VALUES (?, ?, ?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, listing.getSitterId());
            pstmt.setString(2, listing.getBio());
            pstmt.setString(3, listing.getServices());
            pstmt.setDouble(4, listing.getPricePerDay());
            pstmt.setString(5, "Pending");
            pstmt.setString(6, listing.getServiceDetails());

            // Handle the new image column (fall back to default if null)
            if (listing.getServiceImage() != null && !listing.getServiceImage().isEmpty()) {
                pstmt.setString(7, listing.getServiceImage());
            } else {
                pstmt.setString(7, "assets/images/default_service.png");
            }

            int rowsAffected = pstmt.executeUpdate();
            isSuccess = rowsAffected > 0;

        } catch (SQLException e) {
            e.printStackTrace();
        }
        return isSuccess;
    }

    // 2. Coordinator Gets Pending Listings (2.1: findListings())
    public List<serviceListing> getPendingListings() {
        List<serviceListing> pendingListings = new ArrayList<>();
        String sql = "SELECT * FROM servicelisting WHERE status = 'Pending'";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql); ResultSet rs = pstmt.executeQuery()) {

            while (rs.next()) {
                serviceListing listing = new serviceListing();
                listing.setListingId(rs.getInt("listingId"));
                listing.setSitterId(rs.getInt("sitterId"));
                listing.setBio(rs.getString("bio"));
                listing.setServices(rs.getString("services"));
                listing.setPricePerDay(rs.getDouble("pricePerDay"));
                listing.setAverageRating(rs.getDouble("averageRating"));
                listing.setStatus(rs.getString("status"));
                listing.setServiceDetails(rs.getString("serviceDetails"));

                pendingListings.add(listing);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return pendingListings;
    }

    // 3. Coordinator Reviews a Specific Listing (3.1: getListings())
    // Upgraded: Used by both Coordinator (Review) and Pet Owner (View Profile)
    public serviceListing getListingById(int listingId) {
        serviceListing listing = null;

        // Upgraded SQL: Now it JOINs the users table to always fetch the sitter's name
        String sql = "SELECT s.*, u.name AS sitterName, u.profileImage, a.city, \n"
                + "a.latitude, a.longitude \n"
                + "FROM servicelisting s \n"
                + "JOIN user u ON s.sitterId = u.userId \n"
                + "LEFT JOIN address a ON u.userId = a.userId \n"
                + "WHERE s.listingId = ?;";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, listingId);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    listing = new serviceListing();
                    listing.setListingId(rs.getInt("listingId"));
                    listing.setSitterId(rs.getInt("sitterId"));
                    listing.setBio(rs.getString("bio"));
                    listing.setServiceImage(rs.getString("serviceImage"));
                    listing.setServices(rs.getString("services"));
                    listing.setPricePerDay(rs.getDouble("pricePerDay"));
                    listing.setAverageRating(rs.getDouble("averageRating"));
                    listing.setStatus(rs.getString("status"));
                    listing.setProfileImage(rs.getString("profileImage"));
                    listing.setCity(rs.getString("city"));
                    listing.setSitterName(rs.getString("sitterName"));
                    listing.setLatitude(rs.getDouble("latitude"));
                    listing.setLongitude(rs.getDouble("longitude"));
                    listing.setServiceDetails(rs.getString("serviceDetails"));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return listing;
    }

    // 4 & 5. Coordinator Approves/Rejects (4.1 & 5.1: setListingStatus())
    public boolean updateListingStatus(int listingId, String status) {
        boolean isSuccess = false;
        String sql = "UPDATE servicelisting SET status = ? WHERE listingId = ?";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setString(1, status);
            pstmt.setInt(2, listingId);

            int rowsAffected = pstmt.executeUpdate();
            isSuccess = rowsAffected > 0;

        } catch (SQLException e) {
            e.printStackTrace();
        }
        return isSuccess;
    }

    // 6. Pet Owner Searches Approved Listings
    public List<serviceListing> getApprovedListings() {
        List<serviceListing> approvedListings = new ArrayList<>();

        // SQL JOIN to fetch the listing AND the sitter's name from the users table
        // Note: Ensure 'userId' matches the exact primary key column name in your 'users' table (it might be just 'id')
        String sql = "SELECT s.*, u.name AS sitterName, u.profileImage, a.city "
                + "FROM servicelisting s "
                + "JOIN user u ON s.sitterId = u.userId "
                + "LEFT JOIN address a ON u.userId = a.userId "
                + "WHERE s.status = 'Approved'";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql); ResultSet rs = pstmt.executeQuery()) {

            while (rs.next()) {
                serviceListing listing = new serviceListing();
                listing.setListingId(rs.getInt("listingId"));
                listing.setSitterId(rs.getInt("sitterId"));
                listing.setBio(rs.getString("bio"));
                listing.setServiceImage(rs.getString("serviceImage"));
                listing.setPricePerDay(rs.getDouble("pricePerDay"));
                listing.setAverageRating(rs.getDouble("averageRating"));
                listing.setStatus(rs.getString("status"));
                listing.setCity(rs.getString("city"));
                listing.setProfileImage(rs.getString("profileImage"));
                listing.setSitterName(rs.getString("sitterName"));

                String fetchedServices = rs.getString("services");
                if (fetchedServices != null) {
                    fetchedServices = fetchedServices.replaceAll("[\\[\\]\"]", "").replace(",", ", ");
                }
                listing.setServices(fetchedServices != null ? fetchedServices : "Standard Sitter Service");
                approvedListings.add(listing);
                listing.setServiceDetails(rs.getString("serviceDetails"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return approvedListings;
    }

    // 7. Fetch a listing by the Sitter's User ID
    public List<serviceListing> getAllListingsBySitterId(int sitterId) {
        List<serviceListing> listings = new ArrayList<>();
        String sql = "SELECT * FROM servicelisting WHERE sitterId = ? ORDER BY listingId DESC";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, sitterId);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) { // Notice the 'while' loop instead of 'if'
                    serviceListing listing = new serviceListing();
                    listing.setListingId(rs.getInt("listingId"));
                    listing.setSitterId(rs.getInt("sitterId"));
                    listing.setBio(rs.getString("bio"));
                    listing.setServiceImage(rs.getString("serviceImage"));
                    listing.setServices(rs.getString("services"));
                    listing.setPricePerDay(rs.getDouble("pricePerDay"));
                    listing.setAverageRating(rs.getDouble("averageRating"));
                    listing.setStatus(rs.getString("status"));
                    listing.setServiceDetails(rs.getString("serviceDetails"));

                    listings.add(listing);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return listings;
    }

    // 8. Fetch a listing by the Sitter's User ID
    // Fetch listings within a specific radius, sorted by closest first!
    public List<serviceListing> getNearbySitters(double ownerLat, double ownerLng, int radiusKm) {
        List<serviceListing> nearbySitters = new ArrayList<>();

        // Added u.profileImage and a.city to the SELECT statement to match your cards
        String sql = "SELECT s.*, u.name AS sitterName, u.profileImage, a.city, "
                + "(6371 * acos(cos(radians(?)) * cos(radians(a.latitude)) "
                + "* cos(radians(a.longitude) - radians(?)) + sin(radians(?)) "
                + "* sin(radians(a.latitude)))) AS calculated_distance "
                + "FROM servicelisting s "
                + "JOIN user u ON s.sitterId = u.userId "
                + "JOIN address a ON s.sitterId = a.userId "
                + "WHERE s.status = 'APPROVED' "
                + "HAVING calculated_distance <= ? "
                + "ORDER BY calculated_distance ASC";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {

            // 1. Owner Latitude
            pstmt.setDouble(1, ownerLat);
            // 2. Owner Longitude
            pstmt.setDouble(2, ownerLng);
            // 3. Owner Latitude (again for the math)
            pstmt.setDouble(3, ownerLat);
            // 4. The Maximum Distance (e.g., 15km)
            pstmt.setInt(4, radiusKm);

            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    serviceListing listing = new serviceListing();

                    // All the standard listing properties needed for the UI card
                    listing.setListingId(rs.getInt("listingId"));
                    listing.setSitterId(rs.getInt("sitterId"));
                    listing.setBio(rs.getString("bio"));
                    listing.setServiceImage(rs.getString("serviceImage"));
                    listing.setPricePerDay(rs.getDouble("pricePerDay"));
                    listing.setAverageRating(rs.getDouble("averageRating"));
                    listing.setStatus(rs.getString("status"));
                    listing.setCity(rs.getString("city"));
                    listing.setProfileImage(rs.getString("profileImage"));
                    listing.setSitterName(rs.getString("sitterName"));
                    listing.setServiceDetails(rs.getString("serviceDetails"));

                    // Clean the JSON brackets out of the services string
                    String fetchedServices = rs.getString("services");
                    if (fetchedServices != null) {
                        fetchedServices = fetchedServices.replaceAll("[\\[\\]\"]", "").replace(",", ", ");
                    }
                    listing.setServices(fetchedServices != null ? fetchedServices : "Standard Sitter Service");

                    // Save the calculated distance to the object
                    double rawDistance = rs.getDouble("calculated_distance");
                    listing.setDistance(Math.round(rawDistance * 10.0) / 10.0);

                    nearbySitters.add(listing);
                }
            }
        } catch (SQLException e) {
            System.out.println("SQL ERROR IN getNearbySitters: " + e.getMessage());
            e.printStackTrace();
        }
        return nearbySitters;
    }

    // 9. Update existing service listing (Upgraded for Image)
    public boolean updateListing(serviceListing listing) {
        boolean isSuccess = false;

        // COALESCE checks if the new image is NULL. If it is, it keeps the old image!
        String sql = "UPDATE servicelisting SET bio = ?, pricePerDay = ?, serviceDetails = ?, status = 'Pending', serviceImage = COALESCE(?, serviceImage) WHERE listingId = ?";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setString(1, listing.getBio());
            pstmt.setDouble(2, listing.getPricePerDay());
            pstmt.setString(3, listing.getServiceDetails());

            if (listing.getServiceImage() != null && !listing.getServiceImage().isEmpty()) {
                pstmt.setString(4, listing.getServiceImage());
            } else {
                pstmt.setNull(4, java.sql.Types.VARCHAR); // Triggers COALESCE
            }

            pstmt.setInt(5, listing.getListingId());

            int rowsAffected = pstmt.executeUpdate();
            isSuccess = rowsAffected > 0;

        } catch (SQLException e) {
            e.printStackTrace();
        }
        return isSuccess;
    }

    //10. Delete a specific service listing
    public boolean deleteListing(int listingId) {
        String sql = "DELETE FROM servicelisting WHERE listingId = ?";

        try (java.sql.Connection conn = util.DBConnection.getConnection(); java.sql.PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, listingId);

            // Execute the deletion
            int affectedRows = pstmt.executeUpdate();

            // Returns true if successfully deleted, false if nothing was deleted
            return affectedRows > 0;

        } catch (java.sql.SQLException e) {
            System.out.println("SQL Error during listing deletion:");
            e.printStackTrace();
            return false;
        }
    }

    public List<serviceListing> getRecommendedSitters(double ownerLat, double ownerLon, String ownerPetType) {
        List<serviceListing> recommendedList = new ArrayList<>();

        // MASTER SQL QUERY: Joins the actual servicelisting, user, address, and sitter_details tables.
        // It also safely calculates the Acceptance Rate (Total Bookings minus Rejected) without dividing by zero.
        String sql = "SELECT "
                + "sl.listingId, sl.sitterId, sl.bio,sl.serviceImage, sl.services, sl.pricePerDay, sl.serviceDetails, "
                + "u.name AS sitterName, u.profileImage, "
                + "a.city, a.latitude, a.longitude, "
                + "sd.maxHomeCapacity, sd.maxWalkingCapacity, sd.acceptedPets, "
                + "(SELECT AVG(rating) FROM review r WHERE r.listingId = sl.listingId) AS calculatedAvgRating, "
                + "(SELECT COUNT(*) FROM review r WHERE r.listingId = sl.listingId) AS reviewCount, "
                + "(SELECT IFNULL((COUNT(b.bookingId) - SUM(CASE WHEN b.status = 'Rejected' THEN 1 ELSE 0 END)) / NULLIF(COUNT(b.bookingId), 0), 1.0) FROM booking b WHERE b.listingId = sl.listingId) AS acceptanceRate "
                + "FROM servicelisting sl "
                + "JOIN user u ON sl.sitterId = u.userId "
                + "JOIN address a ON sl.sitterId = a.userId "
                + "JOIN sitter_details sd ON sl.sitterId = sd.sitterId "
                + "WHERE sl.status = 'Approved' AND sd.applicationStatus = 'APPROVED'";

        try (java.sql.Connection conn = util.DBConnection.getConnection(); java.sql.PreparedStatement pstmt = conn.prepareStatement(sql); java.sql.ResultSet rs = pstmt.executeQuery()) {

            while (rs.next()) {
                serviceListing listing = new serviceListing();

                // 1. Populate the basic listing details
                listing.setListingId(rs.getInt("listingId"));
                listing.setSitterId(rs.getInt("sitterId"));
                listing.setBio(rs.getString("bio"));
                listing.setServiceImage(rs.getString("serviceImage"));
                listing.setServices(rs.getString("services"));
                listing.setPricePerDay(rs.getDouble("pricePerDay"));
                listing.setServiceDetails(rs.getString("serviceDetails"));

                // 2. Populate the joined table details
                listing.setSitterName(rs.getString("sitterName"));
                listing.setProfileImage(rs.getString("profileImage"));
                listing.setCity(rs.getString("city"));
                listing.setMaxHomeCapacity(rs.getInt("maxHomeCapacity"));
                listing.setMaxWalkingCapacity(rs.getInt("maxWalkingCapacity"));
                listing.setAcceptedPets(rs.getString("acceptedPets"));

                // 3. Extract Math Variables safely
                double sitterLat = rs.getDouble("latitude");
                double sitterLon = rs.getDouble("longitude");
                double price = rs.getDouble("pricePerDay");
                String acceptedPets = rs.getString("acceptedPets");
                String rawServiceString = rs.getString("services");

                double avgRating = rs.getObject("calculatedAvgRating") != null ? rs.getDouble("calculatedAvgRating") : 0.0;
                int reviewCount = rs.getInt("reviewCount");
                double acceptanceRate = rs.getDouble("acceptanceRate");

                // 4. Calculate Distance & Set it in the model (No more 0.0 km!)
                double distanceKm = util.RecommendationEngine.calculateHaversineDistance(ownerLat, ownerLon, sitterLat, sitterLon);
                listing.setDistance(distanceKm);
                listing.setAverageRating(avgRating);
                listing.setReviewCount(reviewCount);

                // 5. Run the Recommendation Engine
                double score = util.RecommendationEngine.calculateMatchScore(
                        ownerLat, ownerLon, ownerPetType,
                        sitterLat, sitterLon, acceptedPets,
                        avgRating, reviewCount, acceptanceRate, price, rawServiceString
                );

                // 6. IDE TERMINAL LOGGING (For your SQA verification)
                // Calculate the point breakdown for the log
                double ratingPoints = (reviewCount == 0) ? (3.5 / 5.0) * 40.0 : (avgRating / 5.0) * 40.0;
                if (reviewCount > 10) {
                    ratingPoints = Math.min(40.0, ratingPoints + 1.0);
                }

                double accPoints = acceptanceRate * 25.0;
                double distPoints = (distanceKm <= 30.0) ? (1.0 - (distanceKm / 30.0)) * 20.0 : 0.0;

                // Re-calculate max price for the log display
                double maxDynamicPrice = util.RecommendationEngine.getDynamicMaxPrice(rawServiceString);
                double pricePoints = (price <= maxDynamicPrice) ? (1.0 - (price / maxDynamicPrice)) * 15.0 : 0.0;

                System.out.println("======================================");
                System.out.println("EVALUATING LISTING: " + rawServiceString + " by " + listing.getSitterName());

                if ("Dog".equalsIgnoreCase(ownerPetType) && "Cats Only".equalsIgnoreCase(acceptedPets)) {
                    System.out.println("HARD GATE FAILED: Sitter is Cats Only. Score reduced to 0.");
                } else {
                    System.out.println("Rating: " + avgRating + " (" + reviewCount + ") -> Earned: " + String.format("%.1f", ratingPoints) + " / 40.0 pts");
                    System.out.println("Accept Rate: " + String.format("%.0f", (acceptanceRate * 100)) + "% -> Earned: " + String.format("%.1f", accPoints) + " / 25.0 pts");
                    System.out.println("Distance: " + String.format("%.2f", distanceKm) + " km -> Earned: " + String.format("%.1f", distPoints) + " / 20.0 pts");

                    // The new Dynamic Price Log!
                    System.out.println("Price: RM " + price + " (Category Max: RM " + maxDynamicPrice + ") -> Earned: " + String.format("%.1f", pricePoints) + " / 15.0 pts");
                }

                System.out.println("--------------------------------------");
                System.out.println("FINAL MATCH SCORE: " + score + " / 100.0");
                System.out.println("======================================");

                // 7. Add to list ONLY if they pass the Halal Hard Gate (Score > 0)
                if (score > 0) {
                    listing.setMatchScore(score);
                    recommendedList.add(listing);
                }
            }
        } catch (Exception e) {
            System.err.println("CRITICAL ERROR IN getRecommendedSitters SQL:");
            e.printStackTrace();
        }

        // 8. SORT the list from Highest Score to Lowest Score
        java.util.Collections.sort(recommendedList, new java.util.Comparator<serviceListing>() {
            @Override
            public int compare(serviceListing s1, serviceListing s2) {
                return Double.compare(s2.getMatchScore(), s1.getMatchScore());
            }
        });

        return recommendedList;
    }
}
