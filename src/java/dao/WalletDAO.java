package dao;

import util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.sql.ResultSet;

public class WalletDAO {

    // 1. Add money when an Owner completes a payment (Used in ProcessPaymentServlet)
    public boolean addFunds(int sitterId, double amount) {
        String sql = "UPDATE sitter_details SET wallet_balance = wallet_balance + ? WHERE sitterId = ?";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setDouble(1, amount);
            ps.setInt(2, sitterId);
            return ps.executeUpdate() > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // 2. Process the instant, automated cashout
    public boolean processInstantCashout(int sitterId, double amount, String bankName, String accountNum) {
        boolean success = false;

        // SQL 1: Deduct the balance (Safeguard: only if they have enough money)
        String deductSql = "UPDATE sitter_details SET wallet_balance = wallet_balance - ? WHERE sitterId = ? AND wallet_balance >= ?";

        // SQL 2: Create the instant "Completed" receipt
        String logSql = "INSERT INTO payout_request (sitterId, amount, bankName, accountNumber, status) VALUES (?, ?, ?, ?, 'Completed')";

        try (Connection conn = DBConnection.getConnection()) {
            // Start transaction: Ensures both commands succeed, or neither do.
            conn.setAutoCommit(false);

            try (PreparedStatement ps1 = conn.prepareStatement(deductSql); PreparedStatement ps2 = conn.prepareStatement(logSql)) {

                // Execute Deduction
                ps1.setDouble(1, amount);
                ps1.setInt(2, sitterId);
                ps1.setDouble(3, amount);

                int rowsUpdated = ps1.executeUpdate();

                if (rowsUpdated > 0) {
                    // If deduction worked, write the receipt
                    ps2.setInt(1, sitterId);
                    ps2.setDouble(2, amount);
                    ps2.setString(3, bankName);
                    ps2.setString(4, accountNum);
                    ps2.executeUpdate();

                    conn.commit(); // Save everything
                    success = true;
                } else {
                    conn.rollback(); // Cancel transaction if they tried to overdraft
                }
            } catch (SQLException ex) {
                conn.rollback();
                ex.printStackTrace();
            } finally {
                conn.setAutoCommit(true);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return success;
    }

    // Fetch All-Time Earnings and Total Completed Jobs in a single query
    public double[] getSitterAllTimeStats(int sitterId) {
        // stats[0] will be total completed jobs, stats[1] will be total all-time earnings
        double[] stats = new double[]{0.0, 0.0};

        // We use a JOIN because the booking table only knows the listingId
        String sql = "SELECT COUNT(b.bookingId) AS totalJobs, SUM(b.totalPrice * 0.90) AS totalEarnings "
                + "FROM booking b "
                + "JOIN servicelisting l ON b.listingId = l.listingId "
                + "WHERE l.sitterId = ? AND b.status IN ('Completed')";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, sitterId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    stats[0] = rs.getDouble("totalJobs");
                    stats[1] = rs.getDouble("totalEarnings");
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        // Safety check: If they have 0 jobs, SUM() might return null which translates to 0.0 in Java.
        return stats;
    }

    // Safely release Escrow funds when a booking is officially Completed
    public boolean releaseEscrowFunds(int bookingId, int sitterId, double bookingTotal) {
        boolean success = false;

        // 1. Calculate the 90% payout for the Sitter
        double payoutAmount = bookingTotal * 0.90;

        // 2. Only update if it is NOT already completed (This prevents double-paying!)
        String updateStatusSql = "UPDATE booking SET status = 'Completed' WHERE bookingId = ? AND status != 'Completed'";

        // 3. Add the money to the Sitter's digital wallet
        String addFundsSql = "UPDATE sitter_details SET wallet_balance = wallet_balance + ? WHERE sitterId = ?";

        // Using fully qualified Connection/PreparedStatement in case you didn't import java.sql.*
        try (java.sql.Connection conn = util.DBConnection.getConnection()) {

            // 🔒 START TRANSACTION: Everything below must succeed, or it all gets cancelled.
            conn.setAutoCommit(false);

            try (java.sql.PreparedStatement ps1 = conn.prepareStatement(updateStatusSql); java.sql.PreparedStatement ps2 = conn.prepareStatement(addFundsSql)) {

                // Attempt to change status to Completed
                ps1.setInt(1, bookingId);
                int rowsUpdated = ps1.executeUpdate();

                if (rowsUpdated > 0) {
                    // Status changed successfully! Now release the money to the wallet.
                    ps2.setDouble(1, payoutAmount);
                    ps2.setInt(2, sitterId);
                    ps2.executeUpdate();

                    conn.commit(); // ✅ Save all changes permanently
                    success = true;
                } else {
                    // Failsafe: Booking was already completed, or ID doesn't exist. Cancel transaction.
                    conn.rollback();
                }
            } catch (java.sql.SQLException ex) {
                conn.rollback(); // Cancel transaction if there's an SQL error
                ex.printStackTrace();
            } finally {
                // Restore default database behavior
                conn.setAutoCommit(true);
            }
        } catch (java.sql.SQLException e) {
            e.printStackTrace();
        }

        return success;
    }
}
