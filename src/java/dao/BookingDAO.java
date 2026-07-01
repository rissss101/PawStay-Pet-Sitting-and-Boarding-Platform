package dao;

import model.Booking;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import util.DBConnection;

public class BookingDAO {

    // ===================================================================================
    // THE GATEKEEPER: Checks Overlap Matrix, Working Hours, and Halal Constraints
    // ===================================================================================
    // NEW: Added petId to the parameters!
    public String checkAvailability(int listingId, int petId, String requestedService, java.sql.Timestamp reqStart, java.sql.Timestamp reqEnd) {
        int maxHome = 1;
        int maxWalk = 1;
        int sitterId = 0;
        String acceptedPets = "Both";
        String petType = "Unknown";

        try (java.sql.Connection conn = util.DBConnection.getConnection()) {

            // 1. Fetch Sitter Constraints AND Halal Preferences
            String capSql = "SELECT sl.sitterId, sd.maxHomeCapacity, sd.maxWalkingCapacity, sd.acceptedPets "
                    + "FROM servicelisting sl "
                    + "JOIN sitter_details sd ON sl.sitterId = sd.sitterId "
                    + "WHERE sl.listingId = ?";

            try (java.sql.PreparedStatement pstmtCap = conn.prepareStatement(capSql)) {
                pstmtCap.setInt(1, listingId);
                try (java.sql.ResultSet rsCap = pstmtCap.executeQuery()) {
                    if (rsCap.next()) {
                        sitterId = rsCap.getInt("sitterId");
                        maxHome = rsCap.getInt("maxHomeCapacity");
                        maxWalk = rsCap.getInt("maxWalkingCapacity");
                        acceptedPets = rsCap.getString("acceptedPets");
                    } else {
                        return "Service listing or sitter details not found.";
                    }
                }
            }

            // 2. Fetch the Pet's Species (Dog or Cat) to check against Halal rules
            String petSql = "SELECT type FROM pet WHERE petId = ?";
            try (java.sql.PreparedStatement pstmtPet = conn.prepareStatement(petSql)) {
                pstmtPet.setInt(1, petId);
                try (java.sql.ResultSet rsPet = pstmtPet.executeQuery()) {
                    if (rsPet.next()) {
                        // Assuming your pet table has a column like 'type' or 'species' containing "Dog" or "Cat"
                        petType = rsPet.getString("type");
                    }
                }
            }
            //2.2 Check for the pet current status if they are already in a booking
            String petOverlapSql = "SELECT serviceName FROM booking "
                    + "WHERE petId = ? "
                    + "AND status IN ('Pending', 'Awaiting Payment', 'Confirmed', 'Pending Handoff', 'In Progress') "
                    + "AND startDate < ? AND endDate > ?";

            try (java.sql.PreparedStatement pstmtPetOverlap = conn.prepareStatement(petOverlapSql)) {
                pstmtPetOverlap.setInt(1, petId);
                pstmtPetOverlap.setTimestamp(2, reqEnd);
                pstmtPetOverlap.setTimestamp(3, reqStart);

                try (java.sql.ResultSet rsPetOverlap = pstmtPetOverlap.executeQuery()) {
                    while (rsPetOverlap.next()) {
                        String conflictingService = rsPetOverlap.getString("serviceName");

                        // --- THE ADD-ON EXCEPTION MATRIX ---
                        boolean isAllowedAddOn = false;

                        // 1. Allow booking Grooming during a long-term stay
                        if (requestedService.equals("Grooming")
                                && (conflictingService.equals("Boarding") || conflictingService.equals("House Sitting") || conflictingService.equals("Pet Daycare"))) {
                            isAllowedAddOn = true;
                        } // 2. Vice-versa: Allow booking a long-term stay even if Grooming is already scheduled
                        else if (conflictingService.equals("Grooming")
                                && (requestedService.equals("Boarding") || requestedService.equals("House Sitting") || requestedService.equals("Pet Daycare"))) {
                            isAllowedAddOn = true;
                        }

                        // If it's NOT an allowed add-on combination (e.g., Boarding overlapping Boarding), block it!
                        if (!isAllowedAddOn) {
                            return "Your pet is already scheduled for " + conflictingService + " during this time!";
                        }
                    }
                }
            }

            // 3. ENFORCE HALAL / PET PREFERENCE
            if ("Cats Only".equalsIgnoreCase(acceptedPets) && "Dog".equalsIgnoreCase(petType)) {
                return "This sitter only accepts cats.";
            } else if ("Dogs Only".equalsIgnoreCase(acceptedPets) && "Cat".equalsIgnoreCase(petType)) {
                return "This sitter only accepts dogs.";
            }

            // 4. ENFORCE WORKING HOURS (8 AM to 5 PM)
            // Only applies to hourly active services, assuming boarding is overnight.
            if (requestedService.equals("Grooming") || requestedService.equals("Dog Walking")) {
                java.time.LocalDateTime startLocal = reqStart.toLocalDateTime();
                java.time.LocalDateTime endLocal = reqEnd.toLocalDateTime();

                // If they try to start before 8 AM or end after 5 PM (17:00)
                if (startLocal.getHour() < 8 || endLocal.getHour() > 17 || (endLocal.getHour() == 17 && endLocal.getMinute() > 0)) {
                    return "This service can only be booked during working hours (8:00 AM - 5:00 PM).";
                }
            }

            // 4.1 ENFORCE SITTER PERSONAL UNAVAILABLE DATES
            String blockSql = "SELECT COUNT(*) FROM unavailable_date "
                    + "WHERE sitterId = ? "
                    + "AND blockedDate BETWEEN DATE(?) AND DATE(?)";

            try (java.sql.PreparedStatement pstmtBlock = conn.prepareStatement(blockSql)) {
                pstmtBlock.setInt(1, sitterId);
                pstmtBlock.setTimestamp(2, reqStart); // MySQL DATE() will safely extract just the day
                pstmtBlock.setTimestamp(3, reqEnd);

                try (java.sql.ResultSet rsBlock = pstmtBlock.executeQuery()) {
                    if (rsBlock.next() && rsBlock.getInt(1) > 0) {
                        return "The sitter has blocked off one or more of your selected dates for personal time.";
                    }
                }
            }

            // 5. Fetch all OVERLAPPING active bookings
            String overlapSql = "SELECT b.serviceName FROM booking b "
                    + "JOIN servicelisting sl ON b.listingId = sl.listingId "
                    + "WHERE sl.sitterId = ? "
                    + "AND b.status IN ('Pending', 'Awaiting Payment', 'Confirmed', 'Pending Handoff', 'In Progress') "
                    + "AND b.startDate < ? AND b.endDate > ?";

            int homePets = 0;
            int walkingDogs = 0;
            int groomingSessions = 0;
            boolean isAway = false;

            try (java.sql.PreparedStatement pstmtOverlap = conn.prepareStatement(overlapSql)) {
                pstmtOverlap.setInt(1, sitterId);
                pstmtOverlap.setTimestamp(2, reqEnd);
                pstmtOverlap.setTimestamp(3, reqStart);

                try (java.sql.ResultSet rsOverlap = pstmtOverlap.executeQuery()) {
                    while (rsOverlap.next()) {
                        String service = rsOverlap.getString("serviceName");
                        if (service == null) {
                            continue;
                        }

                        if (service.equals("House Sitting") || service.equals("Dog Walking")) {
                            isAway = true;
                        }
                        if (service.equals("Boarding") || service.equals("Pet Daycare")) {
                            homePets++;
                        }
                        if (service.equals("Dog Walking")) {
                            walkingDogs++;
                        }
                        if (service.equals("Grooming")) {
                            groomingSessions++;
                        }
                    }
                }
            }

            // 6. Apply Overlap Matrix Rules
            if (requestedService.equals("House Sitting")) {
                if (isAway || homePets > 0 || groomingSessions > 0) {
                    return "Sitter is already booked for another service during these hours.";
                }
            } else if (requestedService.equals("Dog Walking")) {
                if (homePets > 0 || groomingSessions > 0) {
                    return "Sitter is supervising pets at home and cannot leave for a walk.";
                }
                if ((walkingDogs + 1) > maxWalk) {
                    return "Sitter has reached their maximum walking capacity.";
                }
            } else if (requestedService.equals("Boarding") || requestedService.equals("Pet Daycare")) {
                if (isAway) {
                    return "Sitter is scheduled to be away from home during these hours.";
                }
                if ((homePets + 1) > maxHome) {
                    return "Sitter has reached their home capacity limit.";
                }
            } else if (requestedService.equals("Grooming")) {
                if (isAway) {
                    return "Sitter is scheduled to be away from home.";
                }
                if (groomingSessions >= 1) {
                    return "Sitter already has a grooming appointment for this hour.";
                }
            }

        } catch (java.sql.SQLException e) {
            e.printStackTrace();
            return "Database error occurred.";
        }
        return "Available";
    }

    //1.1 Flatpickr function to get all the booking made in 30 days span 
    public java.util.List<String> getDynamicBlockedDates(int sitterId, String requestedService) {
        java.util.List<String> blockedDates = new java.util.ArrayList<>();

        try (java.sql.Connection conn = util.DBConnection.getConnection()) {

            // 1. Get Sitter Capacity details
            int maxHome = 1, maxWalk = 1;
            String capSql = "SELECT maxHomeCapacity, maxWalkingCapacity FROM sitter_details WHERE sitterId = ?";
            try (java.sql.PreparedStatement pstmtCap = conn.prepareStatement(capSql)) {
                pstmtCap.setInt(1, sitterId);
                try (java.sql.ResultSet rsCap = pstmtCap.executeQuery()) {
                    if (rsCap.next()) {
                        maxHome = rsCap.getInt("maxHomeCapacity");
                        maxWalk = rsCap.getInt("maxWalkingCapacity");
                    }
                }
            }

            // 2. Fetch ALL Personal Unavailable Dates for the next 30 days
            java.util.Set<String> personalTimeOff = new java.util.HashSet<>();
            String unavailSql = "SELECT blockedDate FROM unavailable_date WHERE sitterId = ? AND blockedDate >= CURDATE() AND blockedDate <= DATE_ADD(CURDATE(), INTERVAL 30 DAY)";
            try (java.sql.PreparedStatement pstmtUnavail = conn.prepareStatement(unavailSql)) {
                pstmtUnavail.setInt(1, sitterId);
                try (java.sql.ResultSet rsUnavail = pstmtUnavail.executeQuery()) {
                    while (rsUnavail.next()) {
                        personalTimeOff.add(rsUnavail.getDate("blockedDate").toString());
                    }
                }
            }

            // 3. Fetch ALL Active Bookings for the next 30 days
            // We use a custom object or just variables to hold this temporarily
            class ActiveBooking {

                String serviceName;
                java.time.LocalDate startDate;
                java.time.LocalDate endDate;
            }
            java.util.List<ActiveBooking> activeBookings = new java.util.ArrayList<>();

            String activeSql = "SELECT b.serviceName, DATE(b.startDate) as sDate, DATE(b.endDate) as eDate FROM booking b "
                    + "JOIN servicelisting sl ON b.listingId = sl.listingId "
                    + "WHERE sl.sitterId = ? "
                    + "AND b.status IN ('Pending', 'Awaiting Payment', 'Confirmed', 'Pending Handoff', 'In Progress') "
                    + "AND DATE(b.endDate) >= CURDATE() AND DATE(b.startDate) <= DATE_ADD(CURDATE(), INTERVAL 30 DAY)";

            try (java.sql.PreparedStatement pstmtActive = conn.prepareStatement(activeSql)) {
                pstmtActive.setInt(1, sitterId);
                try (java.sql.ResultSet rsActive = pstmtActive.executeQuery()) {
                    while (rsActive.next()) {
                        ActiveBooking ab = new ActiveBooking();
                        ab.serviceName = rsActive.getString("serviceName");
                        ab.startDate = rsActive.getDate("sDate").toLocalDate();
                        ab.endDate = rsActive.getDate("eDate").toLocalDate();
                        activeBookings.add(ab);
                    }
                }
            }

            // 4. The 30-Day Matrix Loop
            java.time.LocalDate checkDate = java.time.LocalDate.now();

            for (int i = 0; i < 30; i++) {
                String currentDateStr = checkDate.toString();

                // Rule 1: Is the sitter on vacation?
                if (personalTimeOff.contains(currentDateStr)) {
                    blockedDates.add(currentDateStr);
                    checkDate = checkDate.plusDays(1);
                    continue;
                }

                // Count overlap for this specific day
                int homePets = 0;
                int hourlySessions = 0;
                boolean isAway = false;

                for (ActiveBooking b : activeBookings) {
                    // If the current checkDate falls within this booking's timeframe
                    if (!checkDate.isBefore(b.startDate) && !checkDate.isAfter(b.endDate)) {
                        if (b.serviceName.equals("House Sitting")) {
                            isAway = true;
                        } else if (b.serviceName.equals("Boarding") || b.serviceName.equals("Pet Daycare")) {
                            homePets++;
                        } else if (b.serviceName.equals("Dog Walking") || b.serviceName.equals("Grooming")) {
                            hourlySessions++;
                        }
                    }
                }

                // Rule 2: Apply your exact CheckAvailability Matrix
                boolean dayIsBlocked = false;

                if (requestedService.equals("House Sitting")) {
                    if (isAway || homePets > 0 || hourlySessions > 0) {
                        dayIsBlocked = true;
                    }
                } else if (requestedService.equals("Dog Walking")) {
                    // Leaving the house! Blocked if Sitter is Away OR watching boarding pets at home.
                    if (isAway || homePets > 0) {
                        dayIsBlocked = true;
                    }
                } else if (requestedService.equals("Grooming")) {
                    // At the house! ONLY blocked if Sitter is Away doing House Sitting elsewhere.
                    // Having boarding pets at home DOES NOT block grooming.
                    if (isAway) {
                        dayIsBlocked = true;
                    }
                } else if (requestedService.equals("Boarding") || requestedService.equals("Pet Daycare")) {
                    // Boarding: Block if away or home capacity is full
                    if (isAway || (homePets + 1) > maxHome) {
                        dayIsBlocked = true;
                    }
                }

                if (dayIsBlocked) {
                    blockedDates.add(currentDateStr);
                }

                checkDate = checkDate.plusDays(1);
            }

        } catch (java.sql.SQLException e) {
            e.printStackTrace();
        }
        return blockedDates;
    }

    // 2. createBooking() (ALTERED to include serviceName)
    public Booking createBooking(Booking booking) {
        // ADDED serviceName to the INSERT
        String sql = "INSERT INTO booking (ownerId, listingId, petId, serviceName, startDate, endDate, totalPrice, status) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, 'Pending')";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql, PreparedStatement.RETURN_GENERATED_KEYS)) {

            pstmt.setInt(1, booking.getOwnerId());
            pstmt.setInt(2, booking.getListingId());
            pstmt.setInt(3, booking.getPetId());
            pstmt.setString(4, booking.getServiceName()); // ADDED THIS
            pstmt.setTimestamp(5, booking.getStartDate());
            pstmt.setTimestamp(6, booking.getEndDate());
            pstmt.setDouble(7, booking.getTotalPrice());

            int affectedRows = pstmt.executeUpdate();

            if (affectedRows > 0) {
                try (ResultSet rs = pstmt.getGeneratedKeys()) {
                    if (rs.next()) {
                        booking.setBookingId(rs.getInt(1));
                        return booking;
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    // 3. Fetch all incoming bookings for a specific Sitter
    public List<Booking> getBookingsForSitter(int sitterId) {
        List<Booking> bookings = new ArrayList<>();

        // CLEANUP: Removed 's.services AS serviceName' because b.* now includes it!
        String sql = "SELECT b.*, u.name AS ownerName, p.name AS petName, p.breed AS petBreed "
                + "FROM booking b "
                + "JOIN servicelisting s ON b.listingId = s.listingId "
                + "LEFT JOIN user u ON b.ownerId = u.userId "
                + "LEFT JOIN pet p ON b.petId = p.petId "
                + "WHERE s.sitterId = ? ORDER BY b.createdAt DESC";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, sitterId);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    Booking b = new Booking();
                    b.setBookingId(rs.getInt("bookingId"));
                    b.setOwnerId(rs.getInt("ownerId"));
                    b.setListingId(rs.getInt("listingId"));
                    b.setPetId(rs.getInt("petId"));
                    b.setStartDate(rs.getTimestamp("startDate"));
                    b.setEndDate(rs.getTimestamp("endDate"));
                    b.setTotalPrice(rs.getDouble("totalPrice"));
                    b.setStatus(rs.getString("status"));
                    b.setCreatedAt(rs.getTimestamp("createdAt"));
                    b.setOwnerName(rs.getString("ownerName"));
                    b.setPetName(rs.getString("petName"));
                    b.setPetBreed(rs.getString("petBreed"));

                    // CLEANUP: Just grab it straight from the booking table! No more Regex.
                    b.setServiceName(rs.getString("serviceName"));

                    bookings.add(b);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return bookings;
    }

    // 4. Update the status of a booking (e.g., to "Waiting for Payment" or "Declined")
    public boolean updateBookingStatus(int bookingId, String incomingStatus) {
        String sql;
        String finalStatus = incomingStatus;

        // 1. Catch ANY variation of the Sitter accepting the job
        if ("Awaiting Payment".equalsIgnoreCase(incomingStatus)
                || "Approve".equalsIgnoreCase(incomingStatus)
                || "Approved".equalsIgnoreCase(incomingStatus)
                || "Accept".equalsIgnoreCase(incomingStatus)) {

            // 2. Force the exact string for your database ENUM
            finalStatus = "Awaiting Payment";

            // 3. Start the 24-hour timer!
            sql = "UPDATE booking SET status = ?, approvedAt = NOW() WHERE bookingId = ?";
        } // For everything else (Rejected, Completed, Cancelled)
        else {
            sql = "UPDATE booking SET status = ? WHERE bookingId = ?";
        }

        try (java.sql.Connection conn = DBConnection.getConnection(); java.sql.PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setString(1, finalStatus);
            pstmt.setInt(2, bookingId);

            return pstmt.executeUpdate() > 0;

        } catch (java.sql.SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    // 5. Get a specific booking by its ID
    // Fetch a single booking by its ID, including the Sitter ID from the listing table
    public Booking getBookingById(int bookingId) {
        Booking b = null;

        // We JOIN servicelisting so we can extract the sitterId for the Escrow payout
        String sql = "SELECT b.*, sl.sitterId "
                + "FROM booking b "
                + "JOIN servicelisting sl ON b.listingId = sl.listingId "
                + "WHERE b.bookingId = ?";

        try (java.sql.Connection conn = util.DBConnection.getConnection(); java.sql.PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, bookingId);

            try (java.sql.ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    b = new Booking();
                    b.setBookingId(rs.getInt("bookingId"));
                    b.setOwnerId(rs.getInt("ownerId"));
                    b.setListingId(rs.getInt("listingId"));

                    // THIS IS THE MAGIC LINE THAT FIXES THE WALLET BUG
                    b.setSitterId(rs.getInt("sitterId"));

                    b.setServiceName(rs.getString("serviceName"));
                    b.setTotalPrice(rs.getDouble("totalPrice"));
                    b.setStatus(rs.getString("status"));
                    b.setPetId(rs.getInt("petId"));

                    // Add date formatting if your model requires it
                    b.setStartDate(rs.getTimestamp("startDate"));
                    b.setEndDate(rs.getTimestamp("endDate"));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return b;
    }

    // 6. Fetch all bookings made by a specific Owner
    public List<Booking> getBookingsForOwner(int ownerId) {
        List<Booking> bookings = new ArrayList<>();

        String sql = "SELECT b.*, u.name AS sitterName, p.name AS petName, p.breed AS petBreed "
                + "FROM `booking` b "
                + "JOIN `servicelisting` s ON b.listingId = s.listingId "
                + "LEFT JOIN `user` u ON s.sitterId = u.userId "
                + "LEFT JOIN `pet` p ON b.petId = p.petId "
                + "WHERE b.ownerId = ? ORDER BY b.createdAt DESC";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, ownerId);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    Booking b = new Booking();
                    b.setBookingId(rs.getInt("bookingId"));
                    b.setOwnerId(rs.getInt("ownerId"));
                    b.setListingId(rs.getInt("listingId"));
                    b.setPetId(rs.getInt("petId"));
                    b.setStartDate(rs.getTimestamp("startDate"));
                    b.setEndDate(rs.getTimestamp("endDate"));
                    b.setTotalPrice(rs.getDouble("totalPrice"));
                    b.setStatus(rs.getString("status"));
                    b.setCreatedAt(rs.getTimestamp("createdAt"));
                    b.setSitterName(rs.getString("sitterName"));
                    b.setPetName(rs.getString("petName"));
                    b.setPetBreed(rs.getString("petBreed"));

                    // FIX: Added the missing service name!
                    b.setServiceName(rs.getString("serviceName"));

                    bookings.add(b);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return bookings;
    }

    // 7.Calculate total platform revenue (10% of all Completed bookings)
    public double getTotalPlatformRevenue() {
        double totalRevenue = 0.0;
        String sql = "SELECT SUM(totalPrice * 0.10) AS revenue FROM `booking` WHERE status = 'Completed'";

        try (java.sql.Connection conn = util.DBConnection.getConnection(); java.sql.PreparedStatement pstmt = conn.prepareStatement(sql); java.sql.ResultSet rs = pstmt.executeQuery()) {

            if (rs.next()) {
                totalRevenue = rs.getDouble("revenue");
            }
        } catch (java.sql.SQLException e) {
            e.printStackTrace();
        }
        return totalRevenue;
    }

    // 7.Check the pending time
    public void expireOldPendingBookings() {
        // MySQL does the heavy lifting with 'NOW() - INTERVAL 24 HOUR'
        System.out.println("--- FIRING PENDING TRAP ---"); // ADD THIS
        String sql = "UPDATE booking SET status = 'Expired' WHERE status = 'Pending' AND createdAt <= (NOW() - INTERVAL 24 HOUR)";

        try (java.sql.Connection conn = DBConnection.getConnection(); java.sql.PreparedStatement pstmt = conn.prepareStatement(sql)) {

            int expiredCount = pstmt.executeUpdate();

            if (expiredCount > 0) {
                System.out.println("System Auto-Clean: Expired " + expiredCount + " pending bookings.");
            }

        } catch (java.sql.SQLException e) {
            System.out.println("SQL ERROR IN PENDING TRAP:"); // ADD THIS
            e.printStackTrace();
        }
    }

    //8.Auto-Cancel the booking if unpaid after 24H
    public void cancelUnpaidBookings() {
        // Free up the Sitter's calendar if the Owner ghosts the payment
        System.out.println("--- FIRING PENDING TRAP ---"); // ADD THIS
        String sql = "UPDATE booking SET status = 'Cancelled (Unpaid)' WHERE status = 'Awaiting Payment' AND approvedAt <= (NOW() - INTERVAL 24 HOUR)";

        try (java.sql.Connection conn = DBConnection.getConnection(); java.sql.PreparedStatement pstmt = conn.prepareStatement(sql)) {

            int cancelledCount = pstmt.executeUpdate();

            if (cancelledCount > 0) {
                System.out.println("Payment Timeout: Auto-cancelled " + cancelledCount + " unpaid bookings.");

                // NOTE: If you are physically storing blocked dates in an UnavailableDates table, 
                // you would also run a quick DELETE query here to free up those dates!
            }

        } catch (java.sql.SQLException e) {
            e.printStackTrace();
            System.out.println("SQL ERROR IN PENDING TRAP:"); // ADD THIS
        }
    }

    //9. Sitter accpetance rate (Rules if sitter didnt accept/ignore pending request)
    public int getSitterAcceptanceRate(int sitterId) {
        int acceptanceRate = 100; // Default for brand new sitters

        // UPGRADED LOGIC: 
        // We use an INNER JOIN to connect the Booking to the specific Sitter's listing.
        String sql = "SELECT COUNT(b.bookingId) as totalResolved, "
                + "SUM(CASE WHEN b.status IN ('Awaiting Payment', 'Confirmed', 'Completed', 'Cancelled (Unpaid)') THEN 1 ELSE 0 END) as totalAccepted "
                + "FROM booking b "
                + "INNER JOIN servicelisting sl ON b.listingId = sl.listingId "
                + "WHERE sl.sitterId = ? AND b.status != 'Pending'";

        try (java.sql.Connection conn = DBConnection.getConnection(); java.sql.PreparedStatement pstmt = conn.prepareStatement(sql)) {

            // This now checks against sl.sitterId!
            pstmt.setInt(1, sitterId);

            try (java.sql.ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    int total = rs.getInt("totalResolved");
                    int accepted = rs.getInt("totalAccepted");

                    // --- THE WIRETAP ---
                    System.out.println("--- RATE CALCULATION FOR SITTER " + sitterId + " ---");
                    System.out.println("Total Resolved Requests: " + total);
                    System.out.println("Total Accepted Requests: " + accepted);

                    if (total > 0) {
                        acceptanceRate = (int) Math.round(((double) accepted / total) * 100);
                        System.out.println("Final Calculated Score: " + acceptanceRate + "%");
                    } else {
                        System.out.println("No resolved requests found. Defaulting to 100%.");
                    }
                    System.out.println("----------------------------------------");
                }
            }
        } catch (java.sql.SQLException e) {
            e.printStackTrace();
        }

        return acceptanceRate;
    }

    //10. Ongoing process when owner want to send the pet to the sitter
    public boolean processDigitalHandshake(int bookingId, String currentStatus, String userRole) {
        String newStatus = null;

        // Rule 1: The Owner drops off the pet
        if ("Confirmed".equals(currentStatus) && "OWNER".equals(userRole)) {
            newStatus = "Pending Handoff";
        } // Rule 2: The Sitter physically receives the pet
        else if ("Pending Handoff".equals(currentStatus) && "SITTER".equals(userRole)) {
            newStatus = "In Progress";
        } // Rule 3: The Sitter finishes the job
        else if ("In Progress".equals(currentStatus) && "SITTER".equals(userRole)) {
            newStatus = "Completed";
        }

        // If the rules are broken (e.g., an Owner tries to click "Completed"), block the update!
        if (newStatus == null) {
            System.out.println("Handshake blocked: Invalid state transition or unauthorized role.");
            return false;
        }

        // Execute the safe update
        String sql = "UPDATE booking SET status = ? WHERE bookingId = ?";
        try (java.sql.Connection conn = DBConnection.getConnection(); java.sql.PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setString(1, newStatus);
            pstmt.setInt(2, bookingId);
            return pstmt.executeUpdate() > 0;

        } catch (java.sql.SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    // ==========================================
    // DYNAMIC HANDSHAKE REMINDER & ESCALATION
    // ==========================================
    public void processDynamicHandshakeReminders() {
        dao.NotificationDAO notifDAO = new dao.NotificationDAO();
        System.out.println("--- FIRING DYNAMIC HANDSHAKE SCANNER ---");

        try (Connection conn = DBConnection.getConnection()) {

            // ---------------------------------------------------------
            // TIER 1: The "Gentle Nudge" (Hourly Services - 30 Mins)
            // ---------------------------------------------------------
            String hourlySql = "SELECT b.bookingId, b.ownerId, b.serviceName FROM booking b "
                    + "WHERE b.status = 'Confirmed' AND b.reminderSent = 0 "
                    + "AND b.serviceName IN ('Dog Walking', 'Grooming') "
                    + "AND b.startDate <= (NOW() - INTERVAL 30 MINUTE)";

            try (PreparedStatement pstmt = conn.prepareStatement(hourlySql); ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    int bookingId = rs.getInt("bookingId");
                    sendReminderAndMarkSent(conn, notifDAO, bookingId, rs.getInt("ownerId"), rs.getString("serviceName"));
                }
            }

            // ---------------------------------------------------------
            // TIER 2: The "Gentle Nudge" (Daily Services - 2 Hours)
            // ---------------------------------------------------------
            String dailySql = "SELECT b.bookingId, b.ownerId, b.serviceName FROM booking b "
                    + "WHERE b.status = 'Confirmed' AND b.reminderSent = 0 "
                    + "AND b.serviceName IN ('Boarding', 'House Sitting', 'Pet Daycare') "
                    + "AND b.startDate <= (NOW() - INTERVAL 2 HOUR)";

            try (PreparedStatement pstmt = conn.prepareStatement(dailySql); ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    int bookingId = rs.getInt("bookingId");
                    sendReminderAndMarkSent(conn, notifDAO, bookingId, rs.getInt("ownerId"), rs.getString("serviceName"));
                }
            }

            // ---------------------------------------------------------
            // TIER 3: The Final Escalation (End Date Passed = Admin Review)
            // ---------------------------------------------------------
            String escalateSql = "SELECT b.bookingId, b.ownerId, sl.sitterId, b.serviceName FROM booking b "
                    + "JOIN servicelisting sl ON b.listingId = sl.listingId "
                    + "WHERE b.status IN ('Confirmed', 'Pending Handoff', 'In Progress') "
                    + "AND b.endDate <= NOW()";

            String updateEscalateSql = "UPDATE booking SET status = 'Disputed' WHERE bookingId = ?";

            try (PreparedStatement pstmtFind = conn.prepareStatement(escalateSql); PreparedStatement pstmtUpdate = conn.prepareStatement(updateEscalateSql); ResultSet rs = pstmtFind.executeQuery()) {

                while (rs.next()) {
                    int bookingId = rs.getInt("bookingId");
                    String service = rs.getString("serviceName");

                    // 1. Freeze the transaction (Using the Disputed ENUM for Admin Review)
                    pstmtUpdate.setInt(1, bookingId);
                    pstmtUpdate.executeUpdate();

                    // 2. Alert both parties
                    notifDAO.addNotification(rs.getInt("ownerId"), "ACTION REQUIRED: Your " + service + " booking ended without a final handshake. An admin will reach out shortly.");
                    notifDAO.addNotification(rs.getInt("sitterId"), "ALERT: The " + service + " booking ended without completion. Payout is paused pending Coordinator review.");

                    System.out.println("System Auto-Clean: Booking " + bookingId + " escalated to Admin Review.");
                }
            }

        } catch (SQLException e) {
            System.err.println("SQL ERROR IN DYNAMIC SCANNER:");
            e.printStackTrace();
        }
    }

    // --- 1. The Helper Method (Updates DB & Triggers Email) ---
    private void sendReminderAndMarkSent(Connection conn, dao.NotificationDAO notifDAO, int bookingId, int ownerId, String service) throws SQLException {
        // 1. Send the polite in-app notification
        notifDAO.addNotification(ownerId, "Friendly Reminder! It's time for your " + service + ". Please click 'Drop-Off' in your dashboard once you hand over your pet.");

        // 2. Fetch the Owner's actual email address and name
        String ownerEmail = "";
        String ownerName = "Pet Owner";
        String emailSql = "SELECT email, name FROM user WHERE userId = ?";
        try (PreparedStatement pstmt = conn.prepareStatement(emailSql)) {
            pstmt.setInt(1, ownerId);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    ownerEmail = rs.getString("email");
                    ownerName = rs.getString("name");
                }
            }
        }

        // 3. Fire the HTML Email!
        if (!ownerEmail.isEmpty()) {
            sendGracePeriodEmail(ownerEmail, ownerName, service, bookingId);
        }

        // 4. Mark reminder as sent so we don't spam them
        String updateMemorySql = "UPDATE booking SET reminderSent = 1 WHERE bookingId = ?";
        try (PreparedStatement pstmt = conn.prepareStatement(updateMemorySql)) {
            pstmt.setInt(1, bookingId);
            pstmt.executeUpdate();
            System.out.println("Sent Nudge: Email and Notification fired for Booking " + bookingId);
        }
    }

    // --- 2. The Email Engine (Beautiful HTML formatting) ---
    private void sendGracePeriodEmail(String toEmail, String ownerName, String service, int bookingId) {
        String senderEmail = "pawstay123@gmail.com";
        String senderPassword = "awcu uvlv yzet qrfr";

        java.util.Properties props = new java.util.Properties();
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.host", "smtp.gmail.com");
        props.put("mail.smtp.port", "587");

        javax.mail.Session session = javax.mail.Session.getInstance(props, new javax.mail.Authenticator() {
            protected javax.mail.PasswordAuthentication getPasswordAuthentication() {
                return new javax.mail.PasswordAuthentication(senderEmail, senderPassword);
            }
        });

        try {
            javax.mail.Message message = new javax.mail.internet.MimeMessage(session);
            message.setFrom(new javax.mail.internet.InternetAddress(senderEmail));
            message.setRecipients(javax.mail.Message.RecipientType.TO, javax.mail.internet.InternetAddress.parse(toEmail));
            message.setSubject("Action Required: Your PawStay " + service + " Booking");

            // Professional HTML Email Content
            String htmlContent = "<div style='font-family: Arial, sans-serif; max-width: 600px; margin: auto; padding: 20px; border: 1px solid #e0e0e0; border-radius: 10px;'>"
                    + "<h2 style='color: #0f766d;'>PawStay Drop-Off Reminder 🐾</h2>"
                    + "<p>Hi <b>" + ownerName + "</b>,</p>"
                    + "<p>We hope your <b>" + service + "</b> (Booking #" + bookingId + ") is off to a great start!</p>"
                    + "<p>This is a gentle reminder that your digital handshake has not been completed yet. Once you have handed over your pet, please log into your dashboard and click the <b>Drop-Off</b> button.</p>"
                    + "<p style='background-color: #f6f8f8; padding: 15px; border-left: 4px solid #0f766d;'>"
                    + "<i>Why is this important?</i> Completing the digital handshake officially starts the clock for your Sitter and ensures the platform's insurance and payment protections are active."
                    + "</p>"
                    + "<p>Thank you for trusting PawStay!</p>"
                    + "</div>";

            message.setContent(htmlContent, "text/html; charset=utf-8");
            javax.mail.Transport.send(message);

        } catch (javax.mail.MessagingException e) {
            System.err.println("Failed to send Grace Period Email to: " + toEmail);
            e.printStackTrace();
        }
    }

    // 11. Get current active booking
    public List<Booking> getActiveOperationalBookings(int userId, String role) {
        List<Booking> activeBookings = new ArrayList<>();
        String sql;

        // CLEANUP: Removed 's.services AS serviceName' from both SQL queries
        if ("SITTER".equals(role)) {
            sql = "SELECT b.*, u.name AS ownerName, p.name AS petName, p.breed AS petBreed "
                    + "FROM booking b "
                    + "JOIN servicelisting s ON b.listingId = s.listingId "
                    + "LEFT JOIN user u ON b.ownerId = u.userId "
                    + "LEFT JOIN pet p ON b.petId = p.petId "
                    + "WHERE s.sitterId = ? AND b.status IN ('Confirmed', 'Pending Handoff', 'In Progress') "
                    + "ORDER BY b.startDate ASC";
        } else {
            sql = "SELECT b.*, u.name AS ownerName, p.name AS petName, p.breed AS petBreed "
                    + "FROM booking b "
                    + "JOIN servicelisting s ON b.listingId = s.listingId "
                    + "LEFT JOIN user u ON b.ownerId = u.userId "
                    + "LEFT JOIN pet p ON b.petId = p.petId "
                    + "WHERE b.ownerId = ? AND b.status IN ('Confirmed', 'Pending Handoff', 'In Progress') "
                    + "ORDER BY b.startDate ASC";
        }

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, userId);

            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    Booking b = new Booking();
                    b.setBookingId(rs.getInt("bookingId"));
                    b.setOwnerId(rs.getInt("ownerId"));
                    b.setListingId(rs.getInt("listingId"));
                    b.setPetId(rs.getInt("petId"));
                    b.setStartDate(rs.getTimestamp("startDate"));
                    b.setEndDate(rs.getTimestamp("endDate"));
                    b.setTotalPrice(rs.getDouble("totalPrice"));
                    b.setStatus(rs.getString("status"));
                    b.setCreatedAt(rs.getTimestamp("createdAt"));
                    b.setOwnerName(rs.getString("ownerName"));
                    b.setPetName(rs.getString("petName"));
                    b.setPetBreed(rs.getString("petBreed"));

                    // CLEANUP: Straight pull from the database. No formatting needed!
                    b.setServiceName(rs.getString("serviceName"));

                    activeBookings.add(b);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return activeBookings;
    }

    // Fetch all bookings that are stuck in Escrow and require Coordinator intervention
    public List<Booking> getStuckBookings() {
        List<Booking> bookings = new ArrayList<>();
        // Joining user tables to easily display Owner and Sitter names on the UI
        // Added sl.sitterId to the SELECT statement!
        String sql = "SELECT b.*, o.name AS ownerName, s.name AS sitterName, sl.sitterId "
                + "FROM booking b "
                + "JOIN user o ON b.ownerId = o.userId "
                + "JOIN servicelisting sl ON b.listingId = sl.listingId "
                + "JOIN user s ON sl.sitterId = s.userId "
                + "WHERE b.status IN ('Disputed', 'Overdue') "
                + "ORDER BY b.createdAt DESC";

        try (java.sql.Connection conn = util.DBConnection.getConnection(); java.sql.PreparedStatement pstmt = conn.prepareStatement(sql); java.sql.ResultSet rs = pstmt.executeQuery()) {

            while (rs.next()) {
                Booking b = new Booking();
                b.setBookingId(rs.getInt("bookingId"));
                b.setOwnerId(rs.getInt("ownerId"));
                b.setListingId(rs.getInt("listingId"));
                b.setSitterId(rs.getInt("sitterId")); // If your Booking model has this
                b.setServiceName(rs.getString("serviceName"));
                b.setStartDate(rs.getTimestamp("startDate"));
                b.setEndDate(rs.getTimestamp("endDate"));
                b.setTotalPrice(rs.getDouble("totalPrice"));
                b.setStatus(rs.getString("status"));

                // You might need to add these transient fields to your Booking.java model if they aren't there yet
                b.setOwnerName(rs.getString("ownerName"));
                b.setSitterName(rs.getString("sitterName"));

                bookings.add(b);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return bookings;
    }
}
