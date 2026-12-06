
package com.library.management.dao;

import com.library.management.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import java.util.HashMap;
import java.util.Map;

public class StudentProfileDAO {

    // Retrieve the profile of the logged-in student
    public Map<String, Object> getStudentProfile(long userId)
            throws SQLException {

        String sql = """
                SELECT user_id, full_name, email, student_id, phone
                FROM users
                WHERE user_id = ?
                  AND role = 'STUDENT'
                """;

        try (Connection connection = DBConnection.getConnection()) {

            if (connection == null) {
                throw new SQLException(
                        "Unable to connect to database.");
            }

            try (PreparedStatement statement =
                         connection.prepareStatement(sql)) {

                statement.setLong(1, userId);

                try (ResultSet rs = statement.executeQuery()) {

                    if (!rs.next()) {
                        return null;
                    }

                    Map<String, Object> profile = new HashMap<>();

                    profile.put("userId",
                            rs.getLong("user_id"));

                    profile.put("fullName",
                            rs.getString("full_name"));

                    profile.put("email",
                            rs.getString("email"));

                    profile.put("studentId",
                            rs.getString("student_id"));

                    profile.put("phone",
                            rs.getString("phone"));

                    return profile;
                }
            }
        }
    }

    // Update only the student's name and phone
    public boolean updateStudentProfile(
            long userId, String fullName, String phone)
            throws SQLException {

        String sql = """
                UPDATE users
                SET full_name = ?,
                    phone = ?
                WHERE user_id = ?
                  AND role = 'STUDENT'
                """;

        try (Connection connection = DBConnection.getConnection()) {

            if (connection == null) {
                throw new SQLException(
                        "Unable to connect to database.");
            }

            try (PreparedStatement statement =
                         connection.prepareStatement(sql)) {

                statement.setString(1, fullName);
                statement.setString(2, phone);
                statement.setLong(3, userId);

                return statement.executeUpdate() == 1;
            }
        }
    }
}
