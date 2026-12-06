package com.library.management.dao;

import com.library.management.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Date;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class ReservationDAO {

    public List<Map<String, Object>> getAllReservations()
            throws SQLException {

        List<Map<String, Object>> reservations = new ArrayList<>();

        String sql = """
                SELECT
                    r.reservation_id,
                    u.student_id AS student_code,
                    u.full_name,
                    b.book_id,
                    b.title,
                    r.reserved_at,
                    r.available_at,
                    r.expires_at,
                    r.status
                FROM reservations r
                JOIN users u ON r.student_id = u.user_id
                JOIN books b ON r.book_id = b.book_id
                ORDER BY r.reserved_at DESC
                """;

        try (Connection connection = DBConnection.getConnection()) {

            if (connection == null) {
                throw new SQLException("Unable to connect to database.");
            }

            try (PreparedStatement statement =
                         connection.prepareStatement(sql);
                 ResultSet rs = statement.executeQuery()) {

                while (rs.next()) {
                    Map<String, Object> reservation = new HashMap<>();

                    reservation.put("reservationId",
                            rs.getLong("reservation_id"));
                    reservation.put("studentId",
                            rs.getString("student_code"));
                    reservation.put("studentName",
                            rs.getString("full_name"));
                    reservation.put("bookId",
                            rs.getLong("book_id"));
                    reservation.put("bookTitle",
                            rs.getString("title"));
                    reservation.put("reservedAt",
                            rs.getTimestamp("reserved_at"));
                    reservation.put("availableAt",
                            rs.getTimestamp("available_at"));
                    reservation.put("expiresAt",
                            rs.getTimestamp("expires_at"));
                    reservation.put("status",
                            rs.getString("status"));

                    reservations.add(reservation);
                }
            }
        }

        return reservations;
    }

    // PENDING -> AVAILABLE
    public void markAvailable(long reservationId) throws SQLException {

        String sql = """
                UPDATE reservations
                SET status = 'AVAILABLE',
                    available_at = CURRENT_TIMESTAMP
                WHERE reservation_id = ?
                  AND status = 'PENDING'
                """;

        try (Connection connection = DBConnection.getConnection()) {

            if (connection == null) {
                throw new SQLException("Database connection failed.");
            }

            try (PreparedStatement statement =
                         connection.prepareStatement(sql)) {

                statement.setLong(1, reservationId);

                if (statement.executeUpdate() != 1) {
                    throw new IllegalArgumentException(
                            "reservation-not-pending");
                }
            }
        }
    }

    // PENDING/AVAILABLE -> CANCELLED or EXPIRED
    public void updateReservationStatus(
            long reservationId, String newStatus) throws SQLException {

        if (!"CANCELLED".equals(newStatus)
                && !"EXPIRED".equals(newStatus)) {
            throw new IllegalArgumentException("invalid-status");
        }

        String sql = """
                UPDATE reservations
                SET status = ?,
                    expires_at = CASE
                        WHEN ? = 'EXPIRED' THEN CURRENT_TIMESTAMP
                        ELSE expires_at
                    END
                WHERE reservation_id = ?
                  AND status IN ('PENDING', 'AVAILABLE')
                """;

        try (Connection connection = DBConnection.getConnection()) {

            if (connection == null) {
                throw new SQLException("Database connection failed.");
            }

            try (PreparedStatement statement =
                         connection.prepareStatement(sql)) {

                statement.setString(1, newStatus);
                statement.setString(2, newStatus);
                statement.setLong(3, reservationId);

                if (statement.executeUpdate() != 1) {
                    throw new IllegalArgumentException(
                            "reservation-not-active");
                }
            }
        }
    }

    // AVAILABLE -> COLLECTED, while creating a borrowing transaction
    public void collectReservation(
            long reservationId,
            long adminId,
            LocalDate dueDate) throws SQLException {

        LocalDate issueDate = LocalDate.now();

        if (reservationId <= 0 || adminId <= 0
                || dueDate == null || !dueDate.isAfter(issueDate)) {
            throw new IllegalArgumentException("invalid-input");
        }

        String reservationSql = """
                SELECT student_id, book_id, status, expires_at
                FROM reservations
                WHERE reservation_id = ?
                FOR UPDATE
                """;

        String studentSql = """
                SELECT user_id
                FROM users
                WHERE user_id = ?
                  AND role = 'STUDENT'
                  AND account_status = 'ACTIVE'
                FOR UPDATE
                """;

        String bookSql = """
                SELECT available_quantity
                FROM books
                WHERE book_id = ?
                FOR UPDATE
                """;

        String insertSql = """
                INSERT INTO borrow_transactions
                (student_id, book_id, issued_by,
                 issue_date, due_date, status)
                VALUES (?, ?, ?, ?, ?, 'ISSUED')
                """;

        String updateBookSql = """
                UPDATE books
                SET available_quantity = available_quantity - 1
                WHERE book_id = ?
                  AND available_quantity > 0
                """;

        String updateReservationSql = """
                UPDATE reservations
                SET status = 'COLLECTED'
                WHERE reservation_id = ?
                  AND status = 'AVAILABLE'
                  AND (expires_at IS NULL
                       OR expires_at >= CURRENT_TIMESTAMP)
                """;

        try (Connection connection = DBConnection.getConnection()) {

            if (connection == null) {
                throw new SQLException("Database connection failed.");
            }

            connection.setAutoCommit(false);

            try {
                long studentId;
                long bookId;

                try (PreparedStatement statement =
                             connection.prepareStatement(reservationSql)) {

                    statement.setLong(1, reservationId);

                    try (ResultSet rs = statement.executeQuery()) {

                        if (!rs.next()) {
                            throw new IllegalArgumentException(
                                    "reservation-not-found");
                        }

                        if (!"AVAILABLE".equals(rs.getString("status"))) {
                            throw new IllegalArgumentException(
                                    "reservation-not-available");
                        }

                        java.sql.Timestamp expiry =
                                rs.getTimestamp("expires_at");

                        if (expiry != null
                                && expiry.toLocalDateTime()
                                .isBefore(java.time.LocalDateTime.now())) {
                            throw new IllegalArgumentException(
                                    "reservation-expired");
                        }

                        studentId = rs.getLong("student_id");
                        bookId = rs.getLong("book_id");
                    }
                }

                try (PreparedStatement statement =
                             connection.prepareStatement(studentSql)) {

                    statement.setLong(1, studentId);

                    try (ResultSet rs = statement.executeQuery()) {
                        if (!rs.next()) {
                            throw new IllegalArgumentException(
                                    "student-inactive");
                        }
                    }
                }

                try (PreparedStatement statement =
                             connection.prepareStatement(bookSql)) {

                    statement.setLong(1, bookId);

                    try (ResultSet rs = statement.executeQuery()) {

                        if (!rs.next()) {
                            throw new IllegalArgumentException(
                                    "book-not-found");
                        }

                        if (rs.getInt("available_quantity") <= 0) {
                            throw new IllegalArgumentException("no-copies");
                        }
                    }
                }

                try (PreparedStatement statement =
                             connection.prepareStatement(insertSql)) {

                    statement.setLong(1, studentId);
                    statement.setLong(2, bookId);
                    statement.setLong(3, adminId);
                    statement.setDate(4, Date.valueOf(issueDate));
                    statement.setDate(5, Date.valueOf(dueDate));

                    statement.executeUpdate();
                }

                try (PreparedStatement statement =
                             connection.prepareStatement(updateBookSql)) {

                    statement.setLong(1, bookId);

                    if (statement.executeUpdate() != 1) {
                        throw new IllegalArgumentException("no-copies");
                    }
                }

                try (PreparedStatement statement =
                             connection.prepareStatement(
                                     updateReservationSql)) {

                    statement.setLong(1, reservationId);

                    if (statement.executeUpdate() != 1) {
                        throw new IllegalArgumentException(
                                "reservation-expired");
                    }
                }

                connection.commit();

            } catch (SQLException | RuntimeException e) {

                try {
                    connection.rollback();
                } catch (SQLException rollbackError) {
                    e.addSuppressed(rollbackError);
                }

                throw e;
            }
        }
    }
}