package com.library.management.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import com.library.management.util.DBConnection;
import com.library.management.util.PasswordUtil;

public class StudentPasswordDAO {

    public static boolean changePassword(
            long userId,
            String currentPassword,
            String newPassword) throws SQLException {

        try (Connection connection = DBConnection.getConnection()) {

            String selectSQL =
                    "SELECT password_hash FROM users " +
                    "WHERE user_id = ? AND role = 'STUDENT'";

            try (PreparedStatement ps =
                    connection.prepareStatement(selectSQL)) {

                ps.setLong(1, userId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (!rs.next()) {
                        return false;
                    }

                    String storedHash = rs.getString("password_hash");

                    if (!PasswordUtil.verifyPassword(
                            currentPassword, storedHash)) {
                        return false;
                    }
                }
            }

            String updateSQL =
                    "UPDATE users SET password_hash = ? " +
                    "WHERE user_id = ? AND role = 'STUDENT'";

            try (PreparedStatement ps =
                    connection.prepareStatement(updateSQL)) {

                ps.setString(1, PasswordUtil.hashPassword(newPassword));
                ps.setLong(2, userId);

                return ps.executeUpdate() == 1;
            }
        }
    }
}