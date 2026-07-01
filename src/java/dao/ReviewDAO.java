package dao;

import model.Review;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import util.DBConnection;

public class ReviewDAO {

    // 1. Add a new review
    public boolean addReview(Review review) {
        String sql = "INSERT INTO `review` (bookingId, listingId, authorId, rating, text, type) VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, review.getBookingId());
            // Handle nullable listingId
            if (review.getListingId() > 0) {
                pstmt.setInt(2, review.getListingId());
            } else {
                pstmt.setNull(2, java.sql.Types.INTEGER);
            }
            pstmt.setInt(3, review.getAuthorId());
            pstmt.setInt(4, review.getRating());
            pstmt.setString(5, review.getText());
            pstmt.setString(6, review.getType());

            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // 2. Get all PUBLIC reviews for a specific service listing
    public List<Review> getPublicReviewsByListingId(int listingId) {
        List<Review> list = new ArrayList<>();
        // Join with User table to get the author's name, filter by 'Public' type
        String sql = "SELECT r.*, u.name AS authorName FROM `review` r "
                + "JOIN `user` u ON r.authorId = u.userId "
                + "WHERE r.listingId = ? AND r.type = 'Public' ORDER BY r.createdAt DESC";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, listingId);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    Review r = new Review();
                    r.setReviewId(rs.getInt("reviewId"));
                    r.setBookingId(rs.getInt("bookingId"));
                    r.setListingId(rs.getInt("listingId"));
                    r.setAuthorId(rs.getInt("authorId"));
                    r.setRating(rs.getInt("rating"));
                    r.setText(rs.getString("text"));
                    r.setType(rs.getString("type"));
                    r.setCreatedAt(rs.getTimestamp("createdAt"));
                    r.setAuthorName(rs.getString("authorName"));
                    list.add(r);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // 3. Check if a specific type of review already exists for this booking
    public boolean hasReviewByType(int bookingId, String type) {
        String sql = "SELECT reviewId FROM `review` WHERE bookingId = ? AND type = ?";
        try (java.sql.Connection conn = util.DBConnection.getConnection(); java.sql.PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, bookingId);
            pstmt.setString(2, type);
            try (java.sql.ResultSet rs = pstmt.executeQuery()) {
                return rs.next();
            }
        } catch (java.sql.SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    // 4. Get all PUBLIC reviews for a specific Sitter (across all their listings)
    public List<Review> getPublicReviewsForSitter(int sitterId) {
        List<Review> list = new ArrayList<>();
        String sql = "SELECT r.*, u.name AS authorName, l.services AS serviceName "
                + "FROM `review` r "
                + "JOIN `user` u ON r.authorId = u.userId "
                + "JOIN `servicelisting` l ON r.listingId = l.listingId "
                + "WHERE l.sitterId = ? AND r.type = 'Public' ORDER BY r.createdAt DESC";

        try (java.sql.Connection conn = util.DBConnection.getConnection(); java.sql.PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, sitterId);
            try (java.sql.ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    Review r = new Review();
                    r.setReviewId(rs.getInt("reviewId"));
                    r.setBookingId(rs.getInt("bookingId"));
                    r.setListingId(rs.getInt("listingId"));
                    r.setAuthorId(rs.getInt("authorId"));
                    r.setRating(rs.getInt("rating"));
                    r.setText(rs.getString("text"));
                    r.setType(rs.getString("type"));
                    r.setCreatedAt(rs.getTimestamp("createdAt"));
                    r.setAuthorName(rs.getString("authorName"));
                    r.setServiceName(rs.getString("serviceName"));
                    list.add(r);
                }
            }
        } catch (java.sql.SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // 5. Get all PRIVATE notes for a specific Pet (Using petId to join!)
    public List<Review> getPrivateNotesForPet(String petName, String ownerName) {
        List<Review> list = new ArrayList<>();

        // 1. Start at review
        // 2. Join booking (this links the review to a specific booking)
        // 3. Join pet using petId (this links the booking to the actual pet!)
        // 4. Join user to get the Sitter's name
        String sql = "SELECT r.*, u.name AS authorName FROM `review` r "
                + "JOIN `booking` b ON r.bookingId = b.bookingId "
                + "JOIN `pet` p ON b.petId = p.petId "
                + "JOIN `user` u ON r.authorId = u.userId "
                + "WHERE p.name = ? AND r.type = 'Private' ORDER BY r.createdAt DESC";

        try (java.sql.Connection conn = util.DBConnection.getConnection(); java.sql.PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setString(1, petName);

            try (java.sql.ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    Review r = new Review();
                    r.setReviewId(rs.getInt("reviewId"));
                    r.setText(rs.getString("text"));
                    r.setCreatedAt(rs.getTimestamp("createdAt"));
                    r.setAuthorName(rs.getString("authorName"));
                    list.add(r);
                }
            }
        } catch (java.sql.SQLException e) {
            System.out.println("SQL ERROR: " + e.getMessage());
            e.printStackTrace();
        }
        return list;
    }

    // 6. Get the Care Instructions for the Pet (Safely via bookingId)
    public String getPetCareInstructions(int bookingId) {
        String instructions = "No specific care instructions provided.";
        String sql = "SELECT p.careInstructions FROM `pet` p "
                + "JOIN `booking` b ON p.petId = b.petId "
                + "WHERE b.bookingId = ?";

        try (java.sql.Connection conn = util.DBConnection.getConnection(); java.sql.PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, bookingId);
            try (java.sql.ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    String dbResult = rs.getString("careInstructions");
                    if (dbResult != null && !dbResult.trim().isEmpty()) {
                        instructions = dbResult;
                    }
                }
            }
        } catch (java.sql.SQLException e) {
            e.printStackTrace();
        }
        return instructions;
    }

    // 7. Get a specific review by Booking ID and Type
    public Review getReviewByBookingAndType(int bookingId, String type) {
        Review review = null;
        String sql = "SELECT r.*, u.name AS authorName FROM `review` r "
                + "JOIN `user` u ON r.authorId = u.userId "
                + "WHERE r.bookingId = ? AND r.type = ?";

        try (java.sql.Connection conn = util.DBConnection.getConnection(); java.sql.PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, bookingId);
            pstmt.setString(2, type);

            try (java.sql.ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    review = new Review();
                    review.setReviewId(rs.getInt("reviewId"));
                    review.setBookingId(rs.getInt("bookingId"));
                    review.setListingId(rs.getInt("listingId"));
                    review.setAuthorId(rs.getInt("authorId"));
                    review.setRating(rs.getInt("rating"));
                    review.setText(rs.getString("text"));
                    review.setType(rs.getString("type"));
                    review.setCreatedAt(rs.getTimestamp("createdAt"));
                    review.setAuthorName(rs.getString("authorName"));
                }
            }
        } catch (java.sql.SQLException e) {
            e.printStackTrace();
        }
        return review;
    }

    // 8. NEW: Get Top Reviews for Landing Page
    public List<Review> getTopReviews(int limit) {
        List<Review> list = new ArrayList<>();

        // Joins with 'user' to get authorName, and 'servicelisting' to get serviceName
        String sql = "SELECT r.*, u.name AS authorName,u.profileImage AS authorImage, l.services AS serviceName "
                + "FROM `review` r "
                + "JOIN `user` u ON r.authorId = u.userId "
                + "LEFT JOIN `servicelisting` l ON r.listingId = l.listingId "
                + "WHERE r.type = 'Public' AND r.rating >= 4 "
                + "ORDER BY r.createdAt DESC LIMIT ?";

        try (java.sql.Connection conn = util.DBConnection.getConnection(); java.sql.PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, limit);

            try (java.sql.ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    Review r = new Review();
                    r.setReviewId(rs.getInt("reviewId"));
                    r.setBookingId(rs.getInt("bookingId"));
                    r.setListingId(rs.getInt("listingId"));
                    r.setAuthorId(rs.getInt("authorId"));
                    r.setRating(rs.getInt("rating"));
                    r.setText(rs.getString("text"));
                    r.setType(rs.getString("type"));
                    r.setCreatedAt(rs.getTimestamp("createdAt"));
                    r.setAuthorName(rs.getString("authorName"));
                    r.setAuthorImage(rs.getString("authorImage"));

                    // Handle comma-separated services cleanly (e.g., "Boarding, Grooming" -> "Boarding")
                    String rawServices = rs.getString("serviceName");
                    if (rawServices != null && !rawServices.isEmpty()) {
                        String cleanServices = rawServices.replaceAll("[\\[\\]\"]", "");
                        r.setServiceName(cleanServices.split(",")[0].trim());
                    } else {
                        r.setServiceName("Pet Service"); // Fallback
                    }

                    list.add(r);
                }
            }
        } catch (java.sql.SQLException e) {
            e.printStackTrace();
        }
        return list;
    }
}
