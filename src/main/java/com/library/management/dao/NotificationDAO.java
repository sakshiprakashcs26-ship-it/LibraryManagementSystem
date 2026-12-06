
package com.library.management.dao;

import com.library.management.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class NotificationDAO {

    // Save a notification for a user
    public boolean createNotification(long userId, String title,
                                      String message, String type)
            throws SQLException {

        String sql = """
                INSERT INTO notifications
                    (user_id, title, message, notification_type)
                VALUES (?, ?, ?, ?)
                """;

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setLong(1, userId);
            ps.setString(2, title);
            ps.setString(3, message);
            ps.setString(4, type);

            return ps.executeUpdate() > 0;
        }
    }

    // Get all notifications for a user
    public List<Map<String, Object>> getNotifications(long userId)
            throws SQLException {

        List<Map<String, Object>> notifications = new ArrayList<>();

        String sql = """
                SELECT notification_id, title, message,
                       notification_type, is_read, created_at
                FROM notifications
                WHERE user_id = ?
                ORDER BY created_at DESC
                """;

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setLong(1, userId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> notification = new HashMap<>();

                    notification.put("notificationId",
                            rs.getLong("notification_id"));
                    notification.put("title", rs.getString("title"));
                    notification.put("message", rs.getString("message"));
                    notification.put("type",
                            rs.getString("notification_type"));
                    notification.put("isRead",
                            rs.getBoolean("is_read"));
                    notification.put("createdAt",
                            rs.getTimestamp("created_at"));

                    notifications.add(notification);
                }
            }
        }

        return notifications;
    }

    // Count unread notifications
    public int getUnreadCount(long userId) throws SQLException {

        String sql = """
                SELECT COUNT(*)
                FROM notifications
                WHERE user_id = ? AND is_read = FALSE
                """;

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setLong(1, userId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }

        return 0;
    }

    // Mark one notification as read
    public boolean markAsRead(long notificationId, long userId)
            throws SQLException {

        String sql = """
                UPDATE notifications
                SET is_read = TRUE
                WHERE notification_id = ? AND user_id = ?
                """;

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setLong(1, notificationId);
            ps.setLong(2, userId);

            return ps.executeUpdate() > 0;
        }
    }

    // Mark all notifications as read
    public boolean markAllAsRead(long userId) throws SQLException {

        String sql = """
                UPDATE notifications
                SET is_read = TRUE
                WHERE user_id = ? AND is_read = FALSE
                """;

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setLong(1, userId);

            return ps.executeUpdate() >= 0;
        }
    }
}
