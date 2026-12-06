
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

public class StudentLibraryDAO {

    // Search books by title, author and category
    public List<Map<String, Object>> searchBooks(
            String keyword, String category) throws SQLException {

        List<Map<String, Object>> books = new ArrayList<>();

        String sql = """
                SELECT book_id, title, author, category,
                       total_quantity, available_quantity
                FROM books
                WHERE (? = '' OR title LIKE ? OR author LIKE ?)
                  AND (? = '' OR category = ?)
                ORDER BY title
                """;

        try (Connection connection = DBConnection.getConnection()) {

            if (connection == null) {
                throw new SQLException("Unable to connect to database.");
            }

            try (PreparedStatement statement =
                         connection.prepareStatement(sql)) {

                String search = keyword == null ? "" : keyword.trim();
                String selectedCategory =
                        category == null ? "" : category.trim();

                statement.setString(1, search);
                statement.setString(2, "%" + search + "%");
                statement.setString(3, "%" + search + "%");
                statement.setString(4, selectedCategory);
                statement.setString(5, selectedCategory);

                try (ResultSet rs = statement.executeQuery()) {

                    while (rs.next()) {

                        Map<String, Object> book = new HashMap<>();

                        book.put("bookId", rs.getLong("book_id"));
                        book.put("title", rs.getString("title"));
                        book.put("author", rs.getString("author"));
                        book.put("category", rs.getString("category"));
                        book.put("totalQuantity",
                                rs.getInt("total_quantity"));
                        book.put("availableQuantity",
                                rs.getInt("available_quantity"));

                        books.add(book);
                    }
                }
            }
        }

        return books;
    }

    // Create a reservation and automatically notify the student
    public void createReservation(long studentUserId, long bookId)
            throws SQLException {

        if (studentUserId <= 0 || bookId <= 0) {
            throw new IllegalArgumentException("invalid");
        }

        String studentSql = """
                SELECT user_id
                FROM users
                WHERE user_id = ?
                  AND role = 'STUDENT'
                  AND account_status = 'ACTIVE'
                FOR UPDATE
                """;

        String bookSql = """
                SELECT book_id, title
                FROM books
                WHERE book_id = ?
                FOR UPDATE
                """;

        String duplicateSql = """
                SELECT reservation_id
                FROM reservations
                WHERE student_id = ?
                  AND book_id = ?
                  AND status IN ('PENDING', 'AVAILABLE')
                LIMIT 1
                FOR UPDATE
                """;

        String insertSql = """
                INSERT INTO reservations
                    (student_id, book_id, status)
                VALUES (?, ?, 'PENDING')
                """;

        String notificationSql = """
                INSERT INTO notifications
                    (user_id, title, message, notification_type, is_read)
                VALUES (?, ?, ?, ?, FALSE)
                """;

        try (Connection connection = DBConnection.getConnection()) {

            if (connection == null) {
                throw new SQLException("Unable to connect to database.");
            }

            connection.setAutoCommit(false);

            try {

                // Verify active student
                try (PreparedStatement statement =
                             connection.prepareStatement(studentSql)) {

                    statement.setLong(1, studentUserId);

                    try (ResultSet rs = statement.executeQuery()) {
                        if (!rs.next()) {
                            throw new IllegalArgumentException("inactive");
                        }
                    }
                }

                // Verify book and retrieve its title
                String bookTitle;

                try (PreparedStatement statement =
                             connection.prepareStatement(bookSql)) {

                    statement.setLong(1, bookId);

                    try (ResultSet rs = statement.executeQuery()) {

                        if (!rs.next()) {
                            throw new IllegalArgumentException(
                                    "book-not-found");
                        }

                        bookTitle = rs.getString("title");
                    }
                }

                // Prevent duplicate active reservations
                try (PreparedStatement statement =
                             connection.prepareStatement(duplicateSql)) {

                    statement.setLong(1, studentUserId);
                    statement.setLong(2, bookId);

                    try (ResultSet rs = statement.executeQuery()) {
                        if (rs.next()) {
                            throw new IllegalArgumentException("duplicate");
                        }
                    }
                }

                // Insert reservation
                try (PreparedStatement statement =
                             connection.prepareStatement(insertSql)) {

                    statement.setLong(1, studentUserId);
                    statement.setLong(2, bookId);

                    statement.executeUpdate();
                }

                // Insert notification for the student
                try (PreparedStatement statement =
                             connection.prepareStatement(notificationSql)) {

                    statement.setLong(1, studentUserId);
                    statement.setString(2, "Reservation Submitted");
                    statement.setString(3,
                            "Your reservation for \"" + bookTitle +
                            "\" has been submitted successfully.");
                    statement.setString(4, "RESERVATION");

                    statement.executeUpdate();
                }

                // Save reservation and notification together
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

    // Retrieve reservations belonging only to the logged-in student
    public List<Map<String, Object>> getMyReservations(
            long studentUserId) throws SQLException {

        List<Map<String, Object>> reservations = new ArrayList<>();

        String sql = """
                SELECT
                    r.reservation_id,
                    b.title,
                    r.reserved_at,
                    r.available_at,
                    r.expires_at,
                    r.status
                FROM reservations r
                JOIN books b ON r.book_id = b.book_id
                WHERE r.student_id = ?
                ORDER BY r.reserved_at DESC
                """;

        try (Connection connection = DBConnection.getConnection()) {

            if (connection == null) {
                throw new SQLException("Unable to connect to database.");
            }

            try (PreparedStatement statement =
                         connection.prepareStatement(sql)) {

                statement.setLong(1, studentUserId);

                try (ResultSet rs = statement.executeQuery()) {

                    while (rs.next()) {

                        Map<String, Object> reservation = new HashMap<>();

                        reservation.put("reservationId",
                                rs.getLong("reservation_id"));
                        reservation.put("bookTitle",
                                rs.getString("title"));
                        reservation.put("reservationDate",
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
        }

        return reservations;
    }
}
