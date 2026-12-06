
package com.library.management.dao;

import com.library.management.util.DBConnection;
import com.library.management.util.PasswordUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class UserDAO {

    // Register a new student in the database
    public boolean registerStudent(
            String fullName,
            String email,
            String studentId,
            String phone,
            String password) throws SQLException {

        String sql = """
                INSERT INTO users
                (full_name, email, student_id, phone, password_hash, role)
                VALUES (?, ?, ?, ?, ?, 'STUDENT')
                """;

        // Hash password before storing it
        String hashedPassword = PasswordUtil.hashPassword(password);

        try (Connection connection = DBConnection.getConnection()) {

            if (connection == null) {
                throw new SQLException("Unable to connect to database.");
            }

            try (PreparedStatement statement =
                         connection.prepareStatement(sql)) {

                statement.setString(1, fullName);
                statement.setString(2, email);
                statement.setString(3, studentId);
                statement.setString(4, phone);
                statement.setString(5, hashedPassword);

                return statement.executeUpdate() > 0;
            }
        }
    }

    // Retrieve all registered student accounts
    public List<Map<String, Object>> getAllStudents()
            throws SQLException {

        List<Map<String, Object>> students = new ArrayList<>();

        String sql = """
                SELECT user_id, full_name, email, student_id,
                       phone, account_status, created_at
                FROM users
                WHERE role = 'STUDENT'
                ORDER BY created_at DESC
                """;

        try (Connection connection = DBConnection.getConnection()) {

            if (connection == null) {
                throw new SQLException("Unable to connect to database.");
            }

            try (PreparedStatement statement =
                         connection.prepareStatement(sql);
                 ResultSet resultSet = statement.executeQuery()) {

                while (resultSet.next()) {

                    Map<String, Object> student = new HashMap<>();

                    student.put("userId",
                            resultSet.getLong("user_id"));

                    student.put("fullName",
                            resultSet.getString("full_name"));

                    student.put("email",
                            resultSet.getString("email"));

                    student.put("studentId",
                            resultSet.getString("student_id"));

                    student.put("phone",
                            resultSet.getString("phone"));

                    student.put("accountStatus",
                            resultSet.getString("account_status"));

                    student.put("createdAt",
                            resultSet.getTimestamp("created_at"));

                    students.add(student);
                }
            }
        }

        return students;
    }

    // Block or unblock a student account
    public boolean updateStudentStatus(
            long userId,
            String status) throws SQLException {

        if (!"ACTIVE".equals(status)
                && !"BLOCKED".equals(status)) {

            throw new IllegalArgumentException(
                    "Invalid account status."
            );
        }

        String sql = """
                UPDATE users
                SET account_status = ?
                WHERE user_id = ?
                AND role = 'STUDENT'
                """;

        try (Connection connection = DBConnection.getConnection()) {

            if (connection == null) {
                throw new SQLException("Unable to connect to database.");
            }

            try (PreparedStatement statement =
                         connection.prepareStatement(sql)) {

                statement.setString(1, status);
                statement.setLong(2, userId);

                return statement.executeUpdate() > 0;
            }
        }
    }
}
