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

public class BookReturnDAO {

    // Get all books that are currently issued
    public List<Map<String, Object>> getIssuedBooks()
            throws SQLException {

        List<Map<String, Object>> issuedBooks = new ArrayList<>();

        String sql = """
                SELECT
                    bt.transaction_id,
                    u.student_id AS student_code,
                    u.full_name,
                    b.book_id,
                    b.title,
                    bt.issue_date,
                    bt.due_date
                FROM borrow_transactions bt
                JOIN users u ON bt.student_id = u.user_id
                JOIN books b ON bt.book_id = b.book_id
                WHERE bt.status = 'ISSUED'
                ORDER BY bt.due_date ASC
                """;

        try (Connection connection = DBConnection.getConnection()) {

            if (connection == null) {
                throw new SQLException("Unable to connect to database.");
            }

            try (PreparedStatement statement =
                         connection.prepareStatement(sql);
                 ResultSet rs = statement.executeQuery()) {

                while (rs.next()) {

                    Map<String, Object> book = new HashMap<>();

                    book.put("transactionId",
                            rs.getLong("transaction_id"));

                    book.put("studentId",
                            rs.getString("student_code"));

                    book.put("studentName",
                            rs.getString("full_name"));

                    book.put("bookId",
                            rs.getLong("book_id"));

                    book.put("bookTitle",
                            rs.getString("title"));

                    book.put("issueDate",
                            rs.getDate("issue_date"));

                    book.put("dueDate",
                            rs.getDate("due_date"));

                    issuedBooks.add(book);
                }
            }
        }

        return issuedBooks;
    }

    // Return a book and automatically notify the student
    public void returnBook(long transactionId)
            throws SQLException {

        if (transactionId <= 0) {
            throw new IllegalArgumentException("not-found");
        }

        String findSql = """
                SELECT
                    bt.student_id,
                    bt.book_id,
                    b.title
                FROM borrow_transactions bt
                JOIN books b ON bt.book_id = b.book_id
                WHERE bt.transaction_id = ?
                  AND bt.status = 'ISSUED'
                FOR UPDATE
                """;

        String returnSql = """
                UPDATE borrow_transactions
                SET status = 'RETURNED',
                    returned_at = CURRENT_DATE
                WHERE transaction_id = ?
                  AND status = 'ISSUED'
                """;

        String quantitySql = """
                UPDATE books
                SET available_quantity = available_quantity + 1
                WHERE book_id = ?
                  AND available_quantity < total_quantity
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

                long studentId;
                long bookId;
                String bookTitle;

                // Find the active borrowing transaction
                try (PreparedStatement statement =
                             connection.prepareStatement(findSql)) {

                    statement.setLong(1, transactionId);

                    try (ResultSet rs = statement.executeQuery()) {

                        if (!rs.next()) {
                            throw new IllegalArgumentException(
                                    "already-returned");
                        }

                        studentId = rs.getLong("student_id");
                        bookId = rs.getLong("book_id");
                        bookTitle = rs.getString("title");
                    }
                }

                // Mark the borrowing transaction as returned
                try (PreparedStatement statement =
                             connection.prepareStatement(returnSql)) {

                    statement.setLong(1, transactionId);

                    if (statement.executeUpdate() != 1) {
                        throw new SQLException(
                                "Unable to update borrowing record.");
                    }
                }

                // Increase the available book quantity
                try (PreparedStatement statement =
                             connection.prepareStatement(quantitySql)) {

                    statement.setLong(1, bookId);

                    if (statement.executeUpdate() != 1) {
                        throw new SQLException(
                                "Unable to update available book quantity.");
                    }
                }

                // Create notification for the student
                try (PreparedStatement statement =
                             connection.prepareStatement(notificationSql)) {

                    statement.setLong(1, studentId);
                    statement.setString(2, "Book Returned Successfully");
                    statement.setString(3,
                            "The book \"" + bookTitle
                                    + "\" has been returned successfully.");
                    statement.setString(4, "BOOK_RETURNED");

                    if (statement.executeUpdate() != 1) {
                        throw new SQLException(
                                "Unable to create return notification.");
                    }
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