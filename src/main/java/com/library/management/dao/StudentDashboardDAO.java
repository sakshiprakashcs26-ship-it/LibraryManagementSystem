
package com.library.management.dao;

import com.library.management.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.HashMap;
import java.util.Map;

public class StudentDashboardDAO {

    public Map<String, Object> getDashboardStats(long studentId)
            throws SQLException {

        Map<String, Object> stats = new HashMap<>();

        String availableSql = """
                SELECT COALESCE(SUM(available_quantity), 0)
                FROM books
                """;

        String borrowedSql = """
                SELECT COUNT(*)
                FROM borrow_transactions
                WHERE student_id = ?
                  AND status = 'ISSUED'
                """;

        String reservationSql = """
                SELECT COUNT(*)
                FROM reservations
                WHERE student_id = ?
                  AND status IN ('PENDING', 'AVAILABLE')
                """;

        String fineSql = """
                SELECT COALESCE(SUM(f.fine_amount), 0)
                FROM fines f
                JOIN borrow_transactions bt
                  ON f.transaction_id = bt.transaction_id
                WHERE bt.student_id = ?
                  AND f.payment_status = 'UNPAID'
                """;

        try (Connection connection = DBConnection.getConnection()) {

            if (connection == null) {
                throw new SQLException("Database connection failed.");
            }

            try (PreparedStatement ps =
                         connection.prepareStatement(availableSql);
                 ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    stats.put("availableBooks", rs.getInt(1));
                }
            }

            try (PreparedStatement ps =
                         connection.prepareStatement(borrowedSql)) {

                ps.setLong(1, studentId);

                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        stats.put("borrowedBooks", rs.getInt(1));
                    }
                }
            }

            try (PreparedStatement ps =
                         connection.prepareStatement(reservationSql)) {

                ps.setLong(1, studentId);

                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        stats.put("reservations", rs.getInt(1));
                    }
                }
            }

            try (PreparedStatement ps =
                         connection.prepareStatement(fineSql)) {

                ps.setLong(1, studentId);

                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        stats.put("unpaidFines", rs.getBigDecimal(1));
                    }
                }
            }
        }

        return stats;
    }
}
