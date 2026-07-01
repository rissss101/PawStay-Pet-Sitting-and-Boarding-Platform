package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;
import model.SitterUpdateRequest;
import util.DBConnection;

public class CoordinatorDAO {

    // Fetch all pending requests for the Coordinator Dashboard
    public List<SitterUpdateRequest> getPendingUpdates() {
        List<SitterUpdateRequest> updates = new ArrayList<>();
        String sql = "SELECT r.*, u.name AS sitterName "
                + "FROM sitter_update_requests r "
                + "JOIN user u ON r.sitterId = u.userId "
                + "WHERE r.status = 'Pending' "
                + "ORDER BY r.requestedAt ASC";

        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql); ResultSet rs = pstmt.executeQuery()) {

            while (rs.next()) {
                SitterUpdateRequest req = new SitterUpdateRequest();
                req.setRequestId(rs.getInt("requestId"));
                req.setSitterId(rs.getInt("sitterId"));
                req.setSitterName(rs.getString("sitterName"));
                req.setRequestedChanges(rs.getString("requested_changes"));
                req.setSupportingProofs(rs.getString("supporting_proofs"));
                req.setStatus(rs.getString("status"));
                req.setRequestedAt(rs.getTimestamp("requestedAt"));
                updates.add(req);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return updates;
    }

    // Fetch a single specific request to process it
    public SitterUpdateRequest getUpdateRequestById(int requestId) {
        String sql = "SELECT * FROM sitter_update_requests WHERE requestId = ?";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, requestId);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    SitterUpdateRequest req = new SitterUpdateRequest();
                    req.setRequestId(rs.getInt("requestId"));
                    req.setSitterId(rs.getInt("sitterId"));
                    req.setRequestedChanges(rs.getString("requested_changes"));
                    req.setSupportingProofs(rs.getString("supporting_proofs"));
                    return req;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    // Mark the request as Approved or Rejected so it disappears from the pending list
    public boolean updateRequestStatus(int requestId, String status) {
        String sql = "UPDATE sitter_update_requests SET status = ? WHERE requestId = ?";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, status);
            pstmt.setInt(2, requestId);
            return pstmt.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
}
