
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
import java.util.HashMap;
import java.util.Map;

@WebServlet("/admin/edit-book")
public class EditBookServlet extends HttpServlet {

    private final BookDAO bookDAO = new BookDAO();

    // Check whether the logged-in user is an Admin
    private boolean isAdmin(HttpServletRequest request) {

        HttpSession session = request.getSession(false);

        return session != null
                && session.getAttribute("userId") != null
                && "ADMIN".equals(session.getAttribute("role"));
    }

    // Open the Edit Book page with existing book details
    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        if (!isAdmin(request)) {
            response.sendRedirect(
                    request.getContextPath() + "/login.jsp");
            return;
        }

        try {
            long bookId = Long.parseLong(request.getParameter("id"));

            if (bookId <= 0) {
                response.sendError(
                        HttpServletResponse.SC_BAD_REQUEST,
                        "Invalid book ID.");
                return;
            }

            Map<String, Object> book = bookDAO.getBookById(bookId);

            if (book == null) {
                response.sendError(
                        HttpServletResponse.SC_NOT_FOUND,
                        "Book not found.");
                return;
            }

            request.setAttribute("book", book);

            request.getRequestDispatcher(
                    "/admin/edit-book.jsp").forward(request, response);

        } catch (NumberFormatException e) {

            response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Invalid book ID.");

        } catch (SQLException e) {

            getServletContext().log("Unable to load book.", e);

            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "Unable to load book.");
        }
    }

    // Save the updated book details
    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        if (!isAdmin(request)) {
            response.sendRedirect(
                    request.getContextPath() + "/login.jsp");
            return;
        }

        request.setCharacterEncoding("UTF-8");

        String idText = request.getParameter("bookId");
        String title = getValue(request, "title");
        String author = getValue(request, "author");
        String category = getValue(request, "category");
        String isbn = getValue(request, "isbn");
        String description = getValue(request, "description");
        String copiesText = getValue(request, "totalCopies");

        long bookId;
        int totalCopies;

        try {
            bookId = Long.parseLong(idText);

            if (bookId <= 0) {
                showError(request, response, bookId,
                        "Invalid book ID.");
                return;
            }

            totalCopies = Integer.parseInt(copiesText);

            if (totalCopies < 1) {
                showError(request, response, bookId,
                        "Total copies must be at least 1.");
                return;
            }

        } catch (NumberFormatException e) {

            showError(request, response, 0,
                    "Please enter a valid book ID and number of copies.");
            return;
        }

        if (title.isEmpty() || author.isEmpty()
                || category.isEmpty() || isbn.isEmpty()) {

            showError(request, response, bookId,
                    "Please fill in all required fields.");
            return;
        }

        try {

            boolean updated = bookDAO.updateBook(
                    bookId,
                    title,
                    author,
                    category,
                    isbn,
                    totalCopies,
                    description
            );

            if (updated) {
                response.sendRedirect(
                        request.getContextPath()
                        + "/admin/books.jsp?updated=true");
            } else {
                showError(request, response, bookId,
                        "Book was not updated. Check the book ID and copy count.");
            }

        } catch (SQLException e) {

            getServletContext().log("Unable to update book.", e);

            if ("23000".equals(e.getSQLState())) {
                showError(request, response, bookId,
                        "This ISBN is already used by another book.");
            } else {
                showError(request, response, bookId,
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
            long bookId,
            String message)
            throws ServletException, IOException {

        request.setAttribute("errorMessage", message);

        if (bookId > 0) {
            try {
                Map<String, Object> book =
                        bookDAO.getBookById(bookId);

                if (book != null) {
                    request.setAttribute("book", book);
                }
            } catch (SQLException e) {
                getServletContext().log(
                        "Unable to reload book details.", e);
            }
        }

        request.getRequestDispatcher(
                "/admin/edit-book.jsp").forward(request, response);
    }
}
