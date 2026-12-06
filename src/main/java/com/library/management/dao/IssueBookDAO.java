
package com.library.management.dao;

import com.library.management.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Date;
import java.time.LocalDate;

public class IssueBookDAO {

    public void issueBook(
            String studentId,
            long bookId,
            long issuedBy,
            LocalDate issueDate,
            LocalDate dueDate) throws SQLException {

        if (studentId == null || studentId.isBlank()
                || bookId <= 0 || issuedBy <= 0
                || issueDate == null || dueDate == null
                || !dueDate.isAfter(issueDate)) {
            throw new IllegalArgumentException("invalid-input");
        }

        String studentSql = """
                SELECT user_id
                FROM users
                WHERE UPPER(TRIM(student_id)) = UPPER(TRIM(?))
                  AND UPPER(TRIM(role)) = 'STUDENT'
                  AND UPPER(TRIM(account_status)) = 'ACTIVE'
                FOR UPDATE
                """;

        String bookSql = """
                SELECT title, available_quantity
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
                long studentUserId;

                // Find and validate student
                try (PreparedStatement statement =
                        connection.prepareStatement(studentSql)) {

                    statement.setString(1, studentId.trim());

                    try (ResultSet rs = statement.executeQuery()) {
                        if (!rs.next()) {
                            throw new IllegalArgumentException(
                                    "student-not-found");
                        }

                        studentUserId = rs.getLong("user_id");
                    }
                }

                // Check book and get its title
                String bookTitle;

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

                        bookTitle = rs.getString("title");
                    }
                }

                // Create borrowing transaction
                try (PreparedStatement statement =
                        connection.prepareStatement(insertSql)) {

                    statement.setLong(1, studentUserId);
                    statement.setLong(2, bookId);
                    statement.setLong(3, issuedBy);
                    statement.setDate(4, Date.valueOf(issueDate));
                    statement.setDate(5, Date.valueOf(dueDate));

                    statement.executeUpdate();
                }

                // Reduce available book quantity
                try (PreparedStatement statement =
                        connection.prepareStatement(updateBookSql)) {

                    statement.setLong(1, bookId);

                    if (statement.executeUpdate() != 1) {
                        throw new IllegalArgumentException("no-copies");
                    }
                }

                // Notify student about successful book issue
                try (PreparedStatement statement =
                        connection.prepareStatement(notificationSql)) {

                    statement.setLong(1, studentUserId);
                    statement.setString(2, "Book Issued Successfully");

                    statement.setString(3,
                            "The book \"" + bookTitle +
                            "\" has been issued to you. Issue Date: " +
                            issueDate + ". Due Date: " + dueDate + ".");

                    statement.setString(4, "BOOK_ISSUED");

                    statement.executeUpdate();
                }

                // Save all changes together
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
