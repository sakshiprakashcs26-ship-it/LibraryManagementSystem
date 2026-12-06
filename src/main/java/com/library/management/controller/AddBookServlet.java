
package com.library.management.controller;

import com.library.management.dao.BookDAO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/admin/add-book")
public class AddBookServlet extends HttpServlet {

    private final BookDAO bookDAO = new BookDAO();

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        // Check that only an administrator can add books
        HttpSession session = request.getSession(false);

        if (session == null
                || session.getAttribute("userId") == null) {

            response.sendRedirect(
                    request.getContextPath() + "/login.jsp"
            );
            return;
        }

        if (!"ADMIN".equals(session.getAttribute("role"))) {
            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Only administrators can add books."
            );
            return;
        }

        String title = getValue(request, "title");
        String author = getValue(request, "author");
        String category = getValue(request, "category");
        String isbn = getValue(request, "isbn");
        String description = getValue(request, "description");
        String copiesText = getValue(request, "totalCopies");

        // Validate required fields
        if (title.isEmpty() || author.isEmpty()
                || category.isEmpty() || isbn.isEmpty()
                || copiesText.isEmpty()) {

            showError(request, response,
                    "Please fill in all required fields.");
            return;
        }

        int totalCopies;

        try {
            totalCopies = Integer.parseInt(copiesText);

            if (totalCopies < 1) {
                showError(request, response,
                        "Total copies must be at least 1.");
                return;
            }

        } catch (NumberFormatException e) {
            showError(request, response,
                    "Please enter a valid number of copies.");
            return;
        }

        try {

            boolean added = bookDAO.addBook(
                    title,
                    author,
                    category,
                    isbn,
                    totalCopies,
                    description
            );

            if (added) {
                response.sendRedirect(
                        request.getContextPath()
                        + "/admin/books.jsp?added=true"
                );
            } else {
                showError(request, response,
                        "Unable to add book. Please try again.");
            }

        } catch (SQLException e) {

            if ("23000".equals(e.getSQLState())) {
                showError(request, response,
                        "This ISBN is already registered.");
            } else {
                getServletContext().log(
                        "Error while adding book.", e
                );

                showError(request, response,
                        "Database error. Please try again.");
            }
        }
    }

    private String getValue(
            HttpServletRequest request, String name) {

        String value = request.getParameter(name);
        return value == null ? "" : value.trim();
    }

    private void showError(
            HttpServletRequest request,
            HttpServletResponse response,
            String message)
            throws ServletException, IOException {

        request.setAttribute("errorMessage", message);

        request.getRequestDispatcher("/admin/add-book.jsp")
                .forward(request, response);
    }
}
