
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

@WebServlet("/student/my-books")
public class MyBooksServlet extends HttpServlet {

    private final StudentBorrowingDAO borrowingDAO =
            new StudentBorrowingDAO();

    // Display currently borrowed books
    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        // Only logged-in students can access this page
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

            List<Map<String, Object>> borrowedBooks =
                    borrowingDAO.getMyBorrowedBooks(studentUserId);

            request.setAttribute(
                    "borrowedBooks", borrowedBooks);

        } catch (SQLException | NumberFormatException e) {

            getServletContext().log(
                    "Unable to retrieve borrowed books.", e);

            request.setAttribute(
                    "borrowedBooks", Collections.emptyList());

            request.setAttribute(
                    "loadError",
                    "Unable to load borrowed books. Please try again.");
        }

        request.getRequestDispatcher(
                "/student/my-books.jsp")
                .forward(request, response);
    }
}
