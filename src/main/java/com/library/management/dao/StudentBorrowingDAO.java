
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

public class StudentBorrowingDAO {

    // Retrieve currently issued books for one student
    public List<Map<String, Object>> getMyBorrowedBooks(
            long studentUserId) throws SQLException {

        List<Map<String, Object>> borrowedBooks =
                new ArrayList<>();

        String sql = """
                SELECT
                    bt.transaction_id,
                    b.title,
                    b.author,
                    bt.issue_date,
                    bt.due_date,
                    bt.status
                FROM borrow_transactions bt
                JOIN books b
                    ON bt.book_id = b.book_id
                WHERE bt.student_id = ?
                  AND bt.status = 'ISSUED'
                ORDER BY bt.due_date ASC
                """;

        try (Connection connection = DBConnection.getConnection()) {

            if (connection == null) {
                throw new SQLException(
                        "Unable to connect to database.");
            }

            try (PreparedStatement statement =
                         connection.prepareStatement(sql)) {

                statement.setLong(1, studentUserId);

                try (ResultSet rs = statement.executeQuery()) {

                    while (rs.next()) {

                        Map<String, Object> book = new HashMap<>();

                        book.put("transactionId",
                                rs.getLong("transaction_id"));

                        book.put("bookTitle",
                                rs.getString("title"));

                        book.put("author",
                                rs.getString("author"));

                        book.put("issueDate",
                                rs.getDate("issue_date"));

                        book.put("dueDate",
                                rs.getDate("due_date"));

                        book.put("status",
                                rs.getString("status"));

                        borrowedBooks.add(book);
                    }
                }
            }
        }

        return borrowedBooks;
    }

    // Retrieve complete borrowing history for one student
    public List<Map<String, Object>> getBorrowingHistory(
            long studentUserId) throws SQLException {

        List<Map<String, Object>> history =
                new ArrayList<>();

        String sql = """
                SELECT
                    bt.transaction_id,
                    b.title,
                    b.author,
                    bt.issue_date,
                    bt.returned_at,
                    bt.status
                FROM borrow_transactions bt
                JOIN books b
                    ON bt.book_id = b.book_id
                WHERE bt.student_id = ?
                ORDER BY bt.issue_date DESC, bt.transaction_id DESC
                """;

        try (Connection connection = DBConnection.getConnection()) {

            if (connection == null) {
                throw new SQLException(
                        "Unable to connect to database.");
            }

            try (PreparedStatement statement =
                         connection.prepareStatement(sql)) {

                statement.setLong(1, studentUserId);

                try (ResultSet rs = statement.executeQuery()) {

                    while (rs.next()) {

                        Map<String, Object> record = new HashMap<>();

                        record.put("transactionId",
                                rs.getLong("transaction_id"));

                        record.put("bookTitle",
                                rs.getString("title"));

                        record.put("author",
                                rs.getString("author"));

                        record.put("issueDate",
                                rs.getDate("issue_date"));

                        record.put("returnDate",
                                rs.getDate("returned_at"));

                        record.put("status",
                                rs.getString("status"));

                        history.add(record);
                    }
                }
            }
        }

        return history;
    }
}
