
package com.library.management.dao;

import com.library.management.util.DBConnection;

import java.math.BigDecimal;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class StudentFineDAO {

    private static final BigDecimal FINE_PER_DAY =
            new BigDecimal("5.00");

    // Update existing unpaid fines and generate new overdue fines
    private void refreshStudentFines(
            Connection connection, long studentUserId)
            throws SQLException {

        String updateSql = """
                UPDATE fines f
                JOIN borrow_transactions bt
                    ON f.transaction_id = bt.transaction_id
                SET
                    f.overdue_days =
                        DATEDIFF(
                            COALESCE(bt.returned_at, CURRENT_DATE),
                            bt.due_date
                        ),
                    f.fine_amount =
                        DATEDIFF(
                            COALESCE(bt.returned_at, CURRENT_DATE),
                            bt.due_date
                        ) * ?
                WHERE bt.student_id = ?
                  AND f.payment_status = 'UNPAID'
                  AND DATEDIFF(
                        COALESCE(bt.returned_at, CURRENT_DATE),
                        bt.due_date
                      ) > 0
                """;

        try (PreparedStatement statement =
                     connection.prepareStatement(updateSql)) {

            statement.setBigDecimal(1, FINE_PER_DAY);
            statement.setLong(2, studentUserId);

            statement.executeUpdate();
        }

        String insertSql = """
                INSERT INTO fines
                    (transaction_id, overdue_days,
                     fine_amount, payment_status)
                SELECT
                    bt.transaction_id,
                    DATEDIFF(
                        COALESCE(bt.returned_at, CURRENT_DATE),
                        bt.due_date
                    ),
                    DATEDIFF(
                        COALESCE(bt.returned_at, CURRENT_DATE),
                        bt.due_date
                    ) * ?,
                    'UNPAID'
                FROM borrow_transactions bt
                LEFT JOIN fines f
                    ON f.transaction_id = bt.transaction_id
                WHERE bt.student_id = ?
                  AND f.fine_id IS NULL
                  AND DATEDIFF(
                        COALESCE(bt.returned_at, CURRENT_DATE),
                        bt.due_date
                      ) > 0
                """;

        try (PreparedStatement statement =
                     connection.prepareStatement(insertSql)) {

            statement.setBigDecimal(1, FINE_PER_DAY);
            statement.setLong(2, studentUserId);

            statement.executeUpdate();
        }
    }

    // Retrieve only the logged-in student's fine records
    public List<Map<String, Object>> getMyFines(long studentUserId)
            throws SQLException {

        List<Map<String, Object>> fines = new ArrayList<>();

        if (studentUserId <= 0) {
            throw new IllegalArgumentException("Invalid student ID.");
        }

        String sql = """
                SELECT
                    f.fine_id,
                    b.title,
                    f.overdue_days,
                    f.fine_amount,
                    f.payment_status,
                    f.paid_at
                FROM fines f
                JOIN borrow_transactions bt
                    ON f.transaction_id = bt.transaction_id
                JOIN books b
                    ON bt.book_id = b.book_id
                WHERE bt.student_id = ?
                ORDER BY f.fine_id DESC
                """;

        try (Connection connection = DBConnection.getConnection()) {

            if (connection == null) {
                throw new SQLException(
                        "Unable to connect to database.");
            }

            boolean oldAutoCommit = connection.getAutoCommit();
            connection.setAutoCommit(false);

            try {

                refreshStudentFines(connection, studentUserId);

                connection.commit();

            } catch (SQLException | RuntimeException e) {

                try {
                    connection.rollback();
                } catch (SQLException rollbackError) {
                    e.addSuppressed(rollbackError);
                }

                throw e;

            } finally {

                connection.setAutoCommit(oldAutoCommit);
            }

            try (PreparedStatement statement =
                         connection.prepareStatement(sql)) {

                statement.setLong(1, studentUserId);

                try (ResultSet rs = statement.executeQuery()) {

                    while (rs.next()) {

                        Map<String, Object> fine = new HashMap<>();

                        fine.put("fineId",
                                rs.getLong("fine_id"));

                        fine.put("bookTitle",
                                rs.getString("title"));

                        fine.put("overdueDays",
                                rs.getInt("overdue_days"));

                        fine.put("fineAmount",
                                rs.getBigDecimal("fine_amount"));

                        fine.put("paymentStatus",
                                rs.getString("payment_status"));

                        fine.put("paidAt",
                                rs.getTimestamp("paid_at"));

                        fines.add(fine);
                    }
                }
            }
        }

        return fines;
    }

    // Calculate the student's unpaid fine total
    public BigDecimal getMyTotalUnpaid(long studentUserId)
            throws SQLException {

        String sql = """
                SELECT COALESCE(SUM(f.fine_amount), 0.00) AS total_unpaid
                FROM fines f
                JOIN borrow_transactions bt
                    ON f.transaction_id = bt.transaction_id
                WHERE bt.student_id = ?
                  AND f.payment_status = 'UNPAID'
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

                    if (rs.next()) {
                        return rs.getBigDecimal("total_unpaid");
                    }
                }
            }
        }

        return BigDecimal.ZERO;
    }
}
