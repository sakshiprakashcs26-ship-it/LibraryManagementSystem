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

public class FineDAO {

    // Configurable library fine rate
    private static final BigDecimal FINE_PER_DAY =
            new BigDecimal("5.00");

    // Generate overdue fines and update existing unpaid fines
    private void refreshOverdueFines(Connection connection)
            throws SQLException {

        String updateSql = """
                UPDATE fines f
                JOIN borrow_transactions bt
                    ON bt.transaction_id = f.transaction_id
                SET
                    f.overdue_days =
                        DATEDIFF(COALESCE(bt.returned_at, CURRENT_DATE),
                                 bt.due_date),
                    f.fine_amount =
                        DATEDIFF(COALESCE(bt.returned_at, CURRENT_DATE),
                                 bt.due_date) * ?
                WHERE f.payment_status = 'UNPAID'
                  AND DATEDIFF(COALESCE(bt.returned_at, CURRENT_DATE),
                               bt.due_date) > 0
                """;

        try (PreparedStatement statement =
                     connection.prepareStatement(updateSql)) {

            statement.setBigDecimal(1, FINE_PER_DAY);
            statement.executeUpdate();
        }

        // Insert fines that do not already exist
        String insertSql = """
                INSERT INTO fines
                    (transaction_id, overdue_days, fine_amount, payment_status)
                SELECT
                    bt.transaction_id,
                    DATEDIFF(COALESCE(bt.returned_at, CURRENT_DATE),
                             bt.due_date),
                    DATEDIFF(COALESCE(bt.returned_at, CURRENT_DATE),
                             bt.due_date) * ?,
                    'UNPAID'
                FROM borrow_transactions bt
                LEFT JOIN fines f
                    ON f.transaction_id = bt.transaction_id
                WHERE f.fine_id IS NULL
                  AND DATEDIFF(COALESCE(bt.returned_at, CURRENT_DATE),
                               bt.due_date) > 0
                """;

        try (PreparedStatement statement =
                     connection.prepareStatement(insertSql)) {

            statement.setBigDecimal(1, FINE_PER_DAY);
            statement.executeUpdate();
        }

        // Notify students about newly generated overdue fines.
        // The transaction ID check prevents duplicate notifications.
        String notificationSql = """
                INSERT INTO notifications
                    (user_id, title, message, notification_type, is_read)
                SELECT
                    u.user_id,
                    'Overdue Fine Generated',
                    CONCAT(
                        'Your overdue fine for transaction #',
                        bt.transaction_id,
                        ' is ₹',
                        CAST(f.fine_amount AS CHAR),
                        ' for ',
                        f.overdue_days,
                        ' overdue day(s).'
                    ),
                    'FINE_GENERATED',
                    FALSE
                FROM fines f
                JOIN borrow_transactions bt
                    ON bt.transaction_id = f.transaction_id
                JOIN users u
                    ON u.user_id = bt.student_id
                WHERE f.payment_status = 'UNPAID'
                  AND f.overdue_days > 0
                  AND NOT EXISTS (
                      SELECT 1
                      FROM notifications n
                      WHERE n.user_id = u.user_id
                        AND n.notification_type = 'FINE_GENERATED'
                        AND LOWER(n.message) LIKE CONCAT(
                            '%transaction #',
                            bt.transaction_id,
                            ' is%'
                        )
                  )
                """;

        try (PreparedStatement statement =
                     connection.prepareStatement(notificationSql)) {

            statement.executeUpdate();
        }
    }

    // Retrieve all fine records
    public List<Map<String, Object>> getAllFines()
            throws SQLException {

        List<Map<String, Object>> fines = new ArrayList<>();

        String sql = """
                SELECT
                    f.fine_id,
                    f.transaction_id,
                    f.overdue_days,
                    f.fine_amount,
                    f.payment_status,
                    f.paid_at,
                    u.student_id AS student_code,
                    u.full_name,
                    bt.status AS book_status
                FROM fines f
                JOIN borrow_transactions bt
                    ON f.transaction_id = bt.transaction_id
                JOIN users u
                    ON bt.student_id = u.user_id
                ORDER BY f.fine_id DESC
                """;

        try (Connection connection = DBConnection.getConnection()) {

            if (connection == null) {
                throw new SQLException("Unable to connect to database.");
            }

            boolean oldAutoCommit = connection.getAutoCommit();
            connection.setAutoCommit(false);

            try {

                refreshOverdueFines(connection);
                connection.commit();

            } catch (SQLException e) {

                connection.rollback();
                throw e;

            } finally {

                connection.setAutoCommit(oldAutoCommit);
            }

            try (PreparedStatement statement =
                         connection.prepareStatement(sql);
                 ResultSet rs = statement.executeQuery()) {

                while (rs.next()) {

                    Map<String, Object> fine = new HashMap<>();

                    fine.put("fineId", rs.getLong("fine_id"));

                    fine.put("transactionId",
                            rs.getLong("transaction_id"));

                    fine.put("overdueDays",
                            rs.getInt("overdue_days"));

                    fine.put("fineAmount",
                            rs.getBigDecimal("fine_amount"));

                    fine.put("paymentStatus",
                            rs.getString("payment_status"));

                    fine.put("paidAt",
                            rs.getTimestamp("paid_at"));

                    fine.put("studentId",
                            rs.getString("student_code"));

                    fine.put("studentName",
                            rs.getString("full_name"));

                    fine.put("bookStatus",
                            rs.getString("book_status"));

                    fines.add(fine);
                }
            }
        }

        return fines;
    }

    // Calculate total unpaid fines
    public BigDecimal getTotalUnpaidAmount() throws SQLException {

        String sql = """
                SELECT COALESCE(SUM(fine_amount), 0.00) AS total_unpaid
                FROM fines
                WHERE payment_status = 'UNPAID'
                """;

        try (Connection connection = DBConnection.getConnection()) {

            if (connection == null) {
                throw new SQLException("Unable to connect to database.");
            }

            try (PreparedStatement statement =
                         connection.prepareStatement(sql);
                 ResultSet rs = statement.executeQuery()) {

                if (rs.next()) {
                    return rs.getBigDecimal("total_unpaid");
                }
            }
        }

        return BigDecimal.ZERO;
    }

    // Mark a fine as paid after its book has been returned
    public boolean markFinePaid(long fineId, long adminId)
            throws SQLException {

        String sql = """
                UPDATE fines f
                JOIN borrow_transactions bt
                    ON f.transaction_id = bt.transaction_id
                SET
                    f.payment_status = 'PAID',
                    f.paid_at = CURRENT_TIMESTAMP,
                    f.marked_paid_by = ?
                WHERE f.fine_id = ?
                  AND f.payment_status = 'UNPAID'
                  AND bt.status = 'RETURNED'
                """;

        try (Connection connection = DBConnection.getConnection()) {

            if (connection == null) {
                throw new SQLException("Unable to connect to database.");
            }

            try (PreparedStatement statement =
                         connection.prepareStatement(sql)) {

                statement.setLong(1, adminId);
                statement.setLong(2, fineId);

                return statement.executeUpdate() > 0;
            }
        }
    }
}