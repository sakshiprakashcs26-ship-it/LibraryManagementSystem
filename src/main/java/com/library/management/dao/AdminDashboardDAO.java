
package com.library.management.dao;

import com.library.management.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.LinkedHashMap;
import java.util.Map;

public class AdminDashboardDAO {

    public Map<String, Integer> getDashboardStats() {

        Map<String, Integer> stats = new LinkedHashMap<>();

        stats.put("totalBooks", 0);
        stats.put("availableBooks", 0);
        stats.put("issuedBooks", 0);
        stats.put("totalStudents", 0);
        stats.put("overdueBooks", 0);
        stats.put("unpaidFines", 0);
        stats.put("activeReservations", 0);

        String[] queries = {
            "SELECT COUNT(*) FROM books",
            "SELECT COALESCE(SUM(available_quantity), 0) FROM books",
            "SELECT COUNT(*) FROM borrow_transactions WHERE status = 'ISSUED'",
            "SELECT COUNT(*) FROM users WHERE role = 'STUDENT'",
            "SELECT COUNT(*) FROM borrow_transactions WHERE status = 'ISSUED' AND due_date < CURDATE()",
            "SELECT COUNT(*) FROM fines WHERE payment_status = 'UNPAID'",
            "SELECT COUNT(*) FROM reservations WHERE status = 'PENDING'"
        };

        String[] keys = {
            "totalBooks",
            "availableBooks",
            "issuedBooks",
            "totalStudents",
            "overdueBooks",
            "unpaidFines",
            "activeReservations"
        };

        try (Connection con = DBConnection.getConnection()) {

            for (int i = 0; i < queries.length; i++) {

                try (PreparedStatement ps = con.prepareStatement(queries[i]);
                     ResultSet rs = ps.executeQuery()) {

                    if (rs.next()) {
                        stats.put(keys[i], rs.getInt(1));
                    }
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return stats;
    }
}
