
package com.library.management.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.HashMap;
import java.util.Map;

import com.library.management.util.DBConnection;

public class AdminProfileDAO {

    public static Map<String, Object> getAdminProfile(long userId)
            throws SQLException {

        String sql = "SELECT user_id, full_name, email, phone " +
                     "FROM users WHERE user_id = ? AND role = 'ADMIN'";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setLong(1, userId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Map<String, Object> profile = new HashMap<>();
                    profile.put("userId", rs.getLong("user_id"));
                    profile.put("fullName", rs.getString("full_name"));
                    profile.put("email", rs.getString("email"));
                    profile.put("phone", rs.getString("phone"));
                    return profile;
                }
            }
        }

        return null;
    }

    public static boolean updateAdminProfile(
            long userId, String fullName, String phone)
            throws SQLException {

        String sql = "UPDATE users SET full_name = ?, phone = ? " +
                     "WHERE user_id = ? AND role = 'ADMIN'";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, fullName);
            ps.setString(2, phone);
            ps.setLong(3, userId);

            return ps.executeUpdate() == 1;
        }
    }
}
