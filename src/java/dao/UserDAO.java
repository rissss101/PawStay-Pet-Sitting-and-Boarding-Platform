package dao;

import model.User;
import util.DBConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class UserDAO {

    public boolean registerUser(User user) {
        // NEW: Added profileImage to the SQL columns and an extra '?' at the end
        String sql = "INSERT INTO user (name, email, passwordHash, role, status, profileImage) VALUES (?, ?, ?, ?, 'ACTIVE', ?)";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setString(1, user.getName());
            pstmt.setString(2, user.getEmail());
            pstmt.setString(3, user.getPassword());
            pstmt.setString(4, user.getRole());
            pstmt.setString(5, "default_avatar.jpg");

            return pstmt.executeUpdate() > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public User loginUser(String email, String password) {
        User user = null;
        // CHANGED: We only search by email now!
        String sql = "SELECT * FROM user WHERE email = ? AND status = 'ACTIVE'";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, email);
            ResultSet rs = pstmt.executeQuery();

            if (rs.next()) {
                String storedHash = rs.getString("passwordHash");

                // NEW: Use BCrypt to check if the entered password matches the stored hash
                if (org.mindrot.jbcrypt.BCrypt.checkpw(password, storedHash)) {
                    user = new User();
                    user.setUserId(rs.getInt("userId"));
                    user.setName(rs.getString("name"));
                    user.setEmail(rs.getString("email"));
                    user.setRole(rs.getString("role"));
                    user.setPhoneNumber(rs.getString("phoneNumber"));
                    user.setStatus(rs.getString("status"));
                    user.setProfileImage(rs.getString("profileImage"));
                    user.setVerified(rs.getBoolean("isVerified"));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return user;
    }

    // ==========================================
    // FORGOT PASSWORD METHODS
    // ==========================================
    // 1. Save the generated token to the database
    public boolean createPasswordResetToken(String email, String token) {
        String sql = "INSERT INTO password_resets (email, token) VALUES (?, ?)";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, email);
            pstmt.setString(2, token);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // 2. Validate the token (Must exist, not be used, and not be expired)
    public String validatePasswordResetToken(String token) {
        String email = null;
        String sql = "SELECT email FROM password_resets WHERE token = ? AND isUsed = 0 AND expiresAt > NOW()";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, token);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                email = rs.getString("email");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return email; // Returns the email if valid, null if invalid/expired
    }

    // 3. Update the user's password with the NEW hash
    public boolean updatePassword(String email, String newHashedPassword) {
        String sql = "UPDATE user SET passwordHash = ? WHERE email = ?";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, newHashedPassword);
            pstmt.setString(2, email);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // 4. Mark the token as used so it cannot be clicked again
    public void markTokenAsUsed(String token) {
        String sql = "UPDATE password_resets SET isUsed = 1 WHERE token = ?";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, token);
            pstmt.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    public boolean updateUserProfile(User user) {
        String sql = "UPDATE user SET name = ?, phoneNumber = ?, profileImage = ? WHERE userId = ?";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, user.getName());
            pstmt.setString(2, user.getPhoneNumber());
            pstmt.setString(3, user.getProfileImage());
            pstmt.setInt(4, user.getUserId());
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

//    Get specific user information for portfolio
    public User getUserById(int userId) {
        User user = null;
        String sql = "SELECT * FROM user WHERE userId = ?";

        try (java.sql.Connection conn = util.DBConnection.getConnection(); java.sql.PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, userId);

            try (java.sql.ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    user = new User();
                    user.setUserId(rs.getInt("userId"));
                    user.setName(rs.getString("name"));
                    user.setEmail(rs.getString("email"));
                    user.setRole(rs.getString("role"));
                    user.setStatus(rs.getString("status"));

                    // Grab the profile image we added earlier!
                    user.setProfileImage(rs.getString("profileImage"));
                }
            }
        } catch (java.sql.SQLException e) {
            e.printStackTrace();
        }
        return user;
    }
    // Add this to UserDAO.java (or AddressDAO.java)

    public String getAddressByUserId(int userId) {
        String address = null;
        String sql = "SELECT full_address FROM address_table WHERE userId = ?";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    address = rs.getString("full_address");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return address;
    }

    // Update sitter profile
    public boolean updateSitterGlobalSettings(int sitterId, String acceptedPets, int maxHome, int maxWalk) {
        String sql = "UPDATE sitter_details SET acceptedPets = ?, maxHomeCapacity = ?, maxWalkingCapacity = ? WHERE sitterId = ?";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setString(1, acceptedPets);
            pstmt.setInt(2, maxHome);
            pstmt.setInt(3, maxWalk);
            pstmt.setInt(4, sitterId);

            return pstmt.executeUpdate() > 0;

        } catch (SQLException e) {
            System.out.println("Error updating global constraints:");
            e.printStackTrace();
            return false;
        }
    }

    // Fetch the Sitter's current wallet balance
    public double getWalletBalance(int sitterId) {
        double balance = 0.00;
        String sql = "SELECT wallet_balance FROM sitter_details WHERE sitterId = ?";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, sitterId);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    balance = rs.getDouble("wallet_balance");
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return balance;
    }

    // For Coordinator
    public List<User> getAllUsers() {
        List<User> users = new ArrayList<>();
        String sql = "SELECT * FROM user";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql); ResultSet rs = pstmt.executeQuery()) {
            while (rs.next()) {
                User u = new User();
                u.setUserId(rs.getInt("userId"));
                u.setName(rs.getString("name"));
                u.setEmail(rs.getString("email"));
                u.setRole(rs.getString("role"));
                u.setStatus(rs.getString("status"));
                users.add(u);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return users;
    }

    public boolean toggleUserStatus(int userId, String newStatus) {
        String sql = "UPDATE user SET status = ? WHERE userId = ?";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, newStatus);
            pstmt.setInt(2, userId);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // 2. Check the current status of a Sitter's application
    public String getApplicationStatus(int sitterId) {
        String sql = "SELECT applicationStatus FROM `sitter_details` WHERE sitterId = ? ORDER BY detailsId DESC LIMIT 1";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, sitterId);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getString("applicationStatus"); // Returns "PENDING", "APPROVED", or "REJECTED"
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return "NONE"; // Means they haven't submitted the form yet
    }

    // Fetch all pending applications for the Coordinator
    public List<model.SitterApplication> getPendingApplications() {
        List<model.SitterApplication> apps = new ArrayList<>();

        // NEW SQL: We now JOIN the address table to fetch the individual location components
        String sql = "SELECT d.*, u.name AS sitterName, "
                + "a.unitNo, a.street, a.city, a.state, a.zipCode "
                + "FROM `sitter_details` d "
                + "JOIN `user` u ON d.sitterId = u.userId "
                + "LEFT JOIN `address` a ON d.sitterId = a.userId "
                + "WHERE d.applicationStatus = 'PENDING' ORDER BY d.appliedAt ASC";

        try (Connection conn = util.DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql); ResultSet rs = pstmt.executeQuery()) {

            while (rs.next()) {
                model.SitterApplication app = new model.SitterApplication();
                app.setDetailsId(rs.getInt("detailsId"));
                app.setSitterId(rs.getInt("sitterId"));
                app.setSitterName(rs.getString("sitterName"));
                app.setIcNumber(rs.getString("icNumber"));
                app.setEmergencyContact(rs.getString("emergencyContact"));
                app.setApplicationStatus(rs.getString("applicationStatus"));
                app.setAppliedAt(rs.getTimestamp("appliedAt"));
                app.setMaxHomeCapacity(rs.getInt("maxHomeCapacity"));
                app.setMaxWalkingCapacity(rs.getInt("maxWalkingCapacity"));
                app.setEnvironmentProofImage(rs.getString("environmentProofImage"));
                app.setAcceptedPets(rs.getString("acceptedPets"));

                // ==========================================
                // REBUILD THE ADDRESS STRING FOR THE UI
                // ==========================================
                String unit = rs.getString("unitNo");
                String street = rs.getString("street");
                String city = rs.getString("city");
                String state = rs.getString("state");
                String zip = rs.getString("zipCode");

                StringBuilder fullAddr = new StringBuilder();
                if (unit != null && !unit.trim().isEmpty()) {
                    fullAddr.append(unit).append(", ");
                }
                if (street != null && !street.trim().isEmpty()) {
                    fullAddr.append(street).append(", ");
                }
                if (city != null && !city.trim().isEmpty()) {
                    fullAddr.append(city).append(", ");
                }
                if (state != null && !state.trim().isEmpty()) {
                    fullAddr.append(state).append(", ");
                }
                if (zip != null && !zip.trim().isEmpty()) {
                    fullAddr.append(zip);
                }

                // Set the combined string back into the model for the JSP to read
                app.setFullAddress(fullAddr.toString());

                apps.add(app);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return apps;
    }

    // Process the Coordinator's decision
    public boolean processApplication(int detailsId, int sitterId, String action) {
        String newStatus = "approve".equals(action) ? "APPROVED" : "REJECTED";
        String updateDetailsSql = "UPDATE `sitter_details` SET applicationStatus = ? WHERE detailsId = ?";
        String verifyUserSql = "UPDATE `user` SET isVerified = 1 WHERE userId = ?";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false); // Start transaction

            try (PreparedStatement pstmt1 = conn.prepareStatement(updateDetailsSql)) {
                pstmt1.setString(1, newStatus);
                pstmt1.setInt(2, detailsId);
                pstmt1.executeUpdate();

                // ONLY verify the user if the Coordinator clicked Approve
                if ("APPROVED".equals(newStatus)) {
                    try (PreparedStatement pstmt2 = conn.prepareStatement(verifyUserSql)) {
                        pstmt2.setInt(1, sitterId);
                        pstmt2.executeUpdate();
                    }
                }

                conn.commit();
                return true;
            } catch (SQLException ex) {
                conn.rollback();
                ex.printStackTrace();
            } finally {
                conn.setAutoCommit(true);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    // Sitter Calendar Management
    // Add a blocked date
    public boolean blockDate(int sitterId, String dateString) {
        String sql = "INSERT INTO unavailable_date (sitterId, blockedDate) VALUES (?, ?)";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, sitterId);
            pstmt.setDate(2, java.sql.Date.valueOf(dateString)); // Expects "YYYY-MM-DD"
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // Remove a blocked date (Unblock)
    public boolean unblockDate(int sitterId, String dateString) {
        String sql = "DELETE FROM unavailable_date WHERE sitterId = ? AND blockedDate = ?";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, sitterId);
            pstmt.setDate(2, java.sql.Date.valueOf(dateString));
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // Fetch all future blocked dates for a sitter (ordered chronologically)
    public List<String> getUnavailableDates(int sitterId) {
        List<String> dates = new ArrayList<>();
        String sql = "SELECT blockedDate FROM unavailable_date WHERE sitterId = ? AND blockedDate >= CURRENT_DATE ORDER BY blockedDate ASC";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, sitterId);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    dates.add(rs.getString("blockedDate"));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return dates;
    }

    public boolean updateBlockedDate(int userId, String oldDate, String newDate) {
        boolean isUpdated = false;
        String sql = "UPDATE unavailable_date SET blockedDate = ? WHERE sitterId = ? AND blockedDate = ?";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setString(1, newDate);
            pstmt.setInt(2, userId);
            pstmt.setString(3, oldDate);

            int rows = pstmt.executeUpdate();
            isUpdated = (rows > 0);

        } catch (SQLException e) {
            e.printStackTrace();
        }
        return isUpdated;
    }

    // ==========================================================
    // NEW METHODS FOR SITTER ONBOARDING & PUBLIC PROFILE
    // ==========================================================
    // 1. Fetch existing environment proofs for a sitter
    public String getEnvironmentProofs(int sitterId) {
        String proofs = "";
        String sql = "SELECT environmentProofImage FROM sitter_details WHERE sitterId = ?";
        try (java.sql.Connection conn = util.DBConnection.getConnection(); java.sql.PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, sitterId);
            try (java.sql.ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    proofs = rs.getString("environmentProofImage");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return proofs != null ? proofs : "";
    }

    // 2. Save or Update Sitter Onboarding Details
    public boolean saveSitterOnboardingDetails(int sitterId, String icNumber, String emergencyContact, int tncAccepted, String acceptedPets, int homeCap, int walkCap, String environmentProofImage) {
        String sql = "INSERT INTO sitter_details "
                + "(sitterId, icNumber, emergencyContact, tncAccepted, acceptedPets, maxHomeCapacity, maxWalkingCapacity, environmentProofImage, applicationStatus) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'PENDING') "
                + "ON DUPLICATE KEY UPDATE "
                + "icNumber = ?, emergencyContact = ?, tncAccepted = ?, acceptedPets = ?, maxHomeCapacity = ?, maxWalkingCapacity = ?, environmentProofImage = ?, applicationStatus = 'Pending'";

        try (java.sql.Connection conn = util.DBConnection.getConnection(); java.sql.PreparedStatement pstmt = conn.prepareStatement(sql)) {

            // Insert variables
            pstmt.setInt(1, sitterId);
            pstmt.setString(2, icNumber);
            pstmt.setString(3, emergencyContact);
            pstmt.setInt(4, tncAccepted);
            pstmt.setString(5, acceptedPets);
            pstmt.setInt(6, homeCap);
            pstmt.setInt(7, walkCap);
            pstmt.setString(8, environmentProofImage);

            // Update variables
            pstmt.setString(9, icNumber);
            pstmt.setString(10, emergencyContact);
            pstmt.setInt(11, tncAccepted);
            pstmt.setString(12, acceptedPets);
            pstmt.setInt(13, homeCap);
            pstmt.setInt(14, walkCap);
            pstmt.setString(15, environmentProofImage);

            return pstmt.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // 3. Fetch existing public gallery images
    public String getPublicGalleryImages(int sitterId) {
        String gallery = "";
        String sql = "SELECT galleryImages FROM sitter_public_profile WHERE sitterId = ?";
        try (java.sql.Connection conn = util.DBConnection.getConnection(); java.sql.PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, sitterId);
            try (java.sql.ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    gallery = rs.getString("galleryImages");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return gallery != null ? gallery : "";
    }

    // 4. Save or Update Public Profile (Bio, Skills, Gallery)
    public boolean savePublicProfile(int sitterId, String bio, String skills, String galleryImages) {
        String sql = "INSERT INTO sitter_public_profile (sitterId, bio, skills, galleryImages) "
                + "VALUES (?, ?, ?, ?) "
                + "ON DUPLICATE KEY UPDATE bio = ?, skills = ?, galleryImages = ?";

        try (java.sql.Connection conn = util.DBConnection.getConnection(); java.sql.PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, sitterId);
            pstmt.setString(2, bio);
            pstmt.setString(3, skills);
            pstmt.setString(4, galleryImages);

            pstmt.setString(5, bio);
            pstmt.setString(6, skills);
            pstmt.setString(7, galleryImages);

            return pstmt.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // 5. Update only the gallery images string (used when deleting an image)
    public boolean updatePublicGalleryImages(int sitterId, String galleryImages) {
        String sql = "UPDATE sitter_public_profile SET galleryImages = ? WHERE sitterId = ?";
        try (java.sql.Connection conn = util.DBConnection.getConnection(); java.sql.PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, galleryImages);
            pstmt.setInt(2, sitterId);
            return pstmt.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // ==========================================================
    // SHADOW UPDATE METHODS (JSON HOLDING AREA)
    // ==========================================================
    // Fetch current capacities to detect if the sitter actually changed them
    public int[] getSitterCapacities(int sitterId) {
        int[] caps = new int[]{1, 1}; // Default [Home, Walk]
        String sql = "SELECT maxHomeCapacity, maxWalkingCapacity FROM sitter_details WHERE sitterId = ?";
        try (java.sql.Connection conn = util.DBConnection.getConnection(); java.sql.PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, sitterId);
            try (java.sql.ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    caps[0] = rs.getInt("maxHomeCapacity");
                    caps[1] = rs.getInt("maxWalkingCapacity");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return caps;
    }

    // Save the requested changes (and prevent spamming the SAME type of request)
    public boolean createUpdateRequest(int sitterId, String requestType, String jsonChanges, String proofs) {

        // 1. DELETE only pending requests of the SAME TYPE (Allows 1 Address and 1 Capacity to exist at the same time)
        String deleteSql = "DELETE FROM sitter_update_requests WHERE sitterId = ? AND status = 'Pending' AND JSON_EXTRACT(requested_changes, '$.type') = ?";
        try (java.sql.Connection conn = util.DBConnection.getConnection(); java.sql.PreparedStatement pstmt = conn.prepareStatement(deleteSql)) {
            pstmt.setInt(1, sitterId);
            pstmt.setString(2, requestType);
            pstmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }

        // 2. INSERT the fresh request
        String insertSql = "INSERT INTO sitter_update_requests (sitterId, requested_changes, supporting_proofs, status) VALUES (?, ?, ?, 'Pending')";
        try (java.sql.Connection conn = util.DBConnection.getConnection(); java.sql.PreparedStatement pstmt = conn.prepareStatement(insertSql)) {
            pstmt.setInt(1, sitterId);
            pstmt.setString(2, jsonChanges);
            pstmt.setString(3, proofs);
            return pstmt.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

}
