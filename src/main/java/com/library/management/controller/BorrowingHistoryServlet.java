
package com.library.management.controller;

import com.library.management.dao.StudentBorrowingDAO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.util.Collections;
import java.util.List;
import java.util.Map;

@WebServlet("/student/borrowing-history")
public class BorrowingHistoryServlet extends HttpServlet {

    private final StudentBorrowingDAO borrowingDAO =
            new StudentBorrowingDAO();

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        // Only the logged-in student can view their own history
        if (session == null
                || session.getAttribute("userId") == null
                || !"STUDENT".equals(session.getAttribute("role"))) {

            response.sendRedirect(
                    request.getContextPath() + "/login.jsp");
            return;
        }

        try {

            long studentUserId = Long.parseLong(
                    session.getAttribute("userId").toString());

            List<Map<String, Object>> history =
                    borrowingDAO.getBorrowingHistory(studentUserId);

            request.setAttribute("borrowingHistory", history);

        } catch (SQLException | NumberFormatException e) {

            getServletContext().log(
                    "Unable to retrieve borrowing history.", e);

            request.setAttribute(
                    "borrowingHistory", Collections.emptyList());

            request.setAttribute(
                    "loadError",
                    "Unable to load borrowing history. Please try again.");
        }

        request.getRequestDispatcher(
                "/student/history.jsp")
                .forward(request, response);
    }
}
