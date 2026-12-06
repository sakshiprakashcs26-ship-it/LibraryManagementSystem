
package com.library.management.dao;

import com.library.management.util.DBConnection;
import com.library.management.util.PasswordUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class LoginDAO {

    // Authenticate an admin or student
    public AuthenticatedUser authenticate(
            String email,
            String password,
            String role) throws SQLException {

        String sql = """
                SELECT user_id, full_name, email,
                       `role`, password_hash, account_status
                FROM users
                WHERE email = ? AND `role` = ?
                """;

        try (Connection connection = DBConnection.getConnection()) {

            if (connection == null) {
                throw new SQLException("Database connection failed.");
            }

            try (PreparedStatement statement =
                         connection.prepareStatement(sql)) {

                statement.setString(1, email);
                statement.setString(2, role);

                try (ResultSet result = statement.executeQuery()) {

                    if (result.next()) {

                        String storedHash =
                                result.getString("password_hash");

                        String accountStatus =
                                result.getString("account_status");

                        boolean passwordCorrect =
                                PasswordUtil.verifyPassword(
                                        password, storedHash
                                );

                        boolean accountActive =
                                "ACTIVE".equals(accountStatus);

                        if (passwordCorrect && accountActive) {

                            return new AuthenticatedUser(
                                    result.getLong("user_id"),
                                    result.getString("full_name"),
                                    result.getString("email"),
                                    result.getString("role")
                            );
                        }
                    }
                }
            }
        }

        // Return null if login details are incorrect
        return null;
    }

    // Stores the authenticated user's basic details
    public static class AuthenticatedUser {

        private final long userId;
        private final String fullName;
        private final String email;
        private final String role;

        public AuthenticatedUser(
                long userId,
                String fullName,
                String email,
                String role) {

            this.userId = userId;
            this.fullName = fullName;
            this.email = email;
            this.role = role;
        }

        public long getUserId() {
            return userId;
        }

        public String getFullName() {
            return fullName;
        }

        public String getEmail() {
            return email;
        }

        public String getRole() {
            return role;
        }
    }
}

