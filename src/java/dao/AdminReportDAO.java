package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.HashMap;
import java.util.Map;
import util.DBConnection;

public class AdminReportDAO {

    public Map<String, Double> getPlatformMetrics() {
        Map<String, Double> metrics = new HashMap<>();

        // Default values
        metrics.put("totalUsers", 0.0);
        metrics.put("activeBookings", 0.0);
        metrics.put("platformRevenue", 0.0);
        metrics.put("pendingDisputes", 0.0);

        String sqlUsers = "SELECT COUNT(*) AS total FROM user WHERE role != 'COORDINATOR'";
        String sqlBookings = "SELECT COUNT(*) AS total FROM booking WHERE status IN ('Confirmed', 'In Progress')";
        // Platform keeps 10% of Completed bookings
        String sqlRevenue = "SELECT COALESCE(SUM(totalPrice * 0.10), 0) AS revenue FROM booking WHERE status = 'Completed'";
        String sqlDisputes = "SELECT COUNT(*) AS total FROM booking WHERE status IN ('Disputed', 'Overdue')";

        try (Connection conn = DBConnection.getConnection()) {
            // Fetch Users
            try (PreparedStatement ps = conn.prepareStatement(sqlUsers); ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    metrics.put("totalUsers", rs.getDouble("total"));
                }
            }
            // Fetch Active Bookings
            try (PreparedStatement ps = conn.prepareStatement(sqlBookings); ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    metrics.put("activeBookings", rs.getDouble("total"));
                }
            }
            // Fetch Revenue
            try (PreparedStatement ps = conn.prepareStatement(sqlRevenue); ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    metrics.put("platformRevenue", rs.getDouble("revenue"));
                }
            }
            // Fetch Disputes
            try (PreparedStatement ps = conn.prepareStatement(sqlDisputes); ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    metrics.put("pendingDisputes", rs.getDouble("total"));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return metrics;
    }

    // Get Data for the Pie Chart (Owners vs Sitters)
    public Map<String, Integer> getUserRoleDistribution() {
        Map<String, Integer> distribution = new java.util.LinkedHashMap<>();
        String sql = "SELECT role, COUNT(*) AS count FROM user WHERE role IN ('OWNER', 'SITTER') GROUP BY role";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                // Capitalize the first letter for nicer UI display
                String role = rs.getString("role").toLowerCase();
                role = role.substring(0, 1).toUpperCase() + role.substring(1);
                distribution.put(role, rs.getInt("count"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return distribution;
    }

    // Get Data for the Bar Chart (Most Popular Services)
    public Map<String, Integer> getBookingServiceDistribution() {
        Map<String, Integer> distribution = new java.util.LinkedHashMap<>();
        // Group by serviceName, ignoring any empty strings
        String sql = "SELECT serviceName, COUNT(*) AS count FROM booking WHERE serviceName != '' GROUP BY serviceName ORDER BY count DESC";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                distribution.put(rs.getString("serviceName"), rs.getInt("count"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return distribution;
    }
}
