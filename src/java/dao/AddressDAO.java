package dao;

import model.Address;
import util.DBConnection;
import java.sql.*;

public class AddressDAO {

    public Address getAddressByUserId(int userId) {
        Address addr = null;
        String sql = "SELECT * FROM address WHERE userId = ?";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, userId);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                addr = new Address();
                addr.setAddressId(rs.getInt("addressId"));
                addr.setUserId(rs.getInt("userId"));
                addr.setUnitNo(rs.getString("unitNo")); // <-- NEW
                addr.setStreet(rs.getString("street"));
                addr.setCity(rs.getString("city"));
                addr.setState(rs.getString("state"));
                addr.setZipCode(rs.getString("zipCode"));
                addr.setLatitude(rs.getDouble("latitude"));
                addr.setLongitude(rs.getDouble("longitude"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return addr;
    }

    public boolean saveOrUpdateAddress(Address addr) {
        Address existing = getAddressByUserId(addr.getUserId());
        String sql;

        if (existing == null) {
            // NEW: Insert unitNo
            sql = "INSERT INTO address (unitNo, street, city, state, zipCode, latitude, longitude, userId) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        } else {
            // NEW: Update unitNo
            sql = "UPDATE address SET unitNo = ?, street = ?, city = ?, state = ?, zipCode = ?, latitude = ?, longitude = ? WHERE userId = ?";
        }

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setString(1, addr.getUnitNo()); // <-- NEW
            pstmt.setString(2, addr.getStreet());
            pstmt.setString(3, addr.getCity());
            pstmt.setString(4, addr.getState());
            pstmt.setString(5, addr.getZipCode());
            pstmt.setDouble(6, addr.getLatitude());
            pstmt.setDouble(7, addr.getLongitude());
            pstmt.setInt(8, addr.getUserId());

            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // Add this to AddressDAO.java
    public String getFormattedAddressString(int userId) {
        // 1. Call your existing method to get the object
        Address addr = getAddressByUserId(userId);

        // 2. If the user has no address in the database, return null safely
        if (addr == null) {
            return null;
        }

        // 3. Format the pieces into a single Google-Maps-friendly string
        String unit = (addr.getUnitNo() != null && !addr.getUnitNo().trim().isEmpty())
                ? addr.getUnitNo().trim() + " " : "";

        return unit + ", " + addr.getStreet() + ", "
                + addr.getCity() + ", "
                + addr.getState() + " "
                + addr.getZipCode();
    }
}
