package dao;

import model.Notification;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import util.DBConnection;

public class NotificationDAO {

    // 1. Create a new notification
    public void addNotification(int userId, String message) {
        String sql = "INSERT INTO notification (userId, message, isRead) VALUES (?, ?, 0)";
        try (Connection conn = DBConnection.getConnection(); // Adjust to your DB connection class
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, userId);
            pstmt.setString(2, message);
            pstmt.executeUpdate();
            
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    // 2. Get unread notifications for a specific user
    public List<Notification> getUnreadNotificationsByUserId(int userId) {
        List<Notification> notifications = new ArrayList<>();
        String sql = "SELECT * FROM notification WHERE userId = ? AND isRead = 0 ORDER BY createdAt DESC";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
             
            pstmt.setInt(1, userId);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    Notification notif = new Notification();
                    notif.setNotificationId(rs.getInt("notificationId"));
                    notif.setUserId(rs.getInt("userId"));
                    notif.setMessage(rs.getString("message"));
                    notif.setRead(rs.getBoolean("isRead"));
                    notif.setCreatedAt(rs.getTimestamp("createdAt"));
                    notifications.add(notif);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return notifications;
    }

    // 3. Mark a notification as read
    public void markAsRead(int notificationId) {
        String sql = "UPDATE notification SET isRead = 1 WHERE notificationId = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, notificationId);
            pstmt.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    
    // 4. NEW: Mark ALL notifications as read for a specific user
    public void markAllAsRead(int userId) {
        String sql = "UPDATE notification SET isRead = 1 WHERE userId = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
             
            pstmt.setInt(1, userId);
            pstmt.executeUpdate();
            
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}