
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

@WebServlet("/admin/delete-book")
public class DeleteBookServlet extends HttpServlet {

    private final BookDAO bookDAO = new BookDAO();

    private boolean isAdmin(HttpServletRequest request) {
        HttpSession session = request.getSession(false);

        return session != null
                && session.getAttribute("userId") != null
                && "ADMIN".equals(session.getAttribute("role"));
    }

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

        String idText = request.getParameter("bookId");

        try {
            long bookId = Long.parseLong(idText);

            if (bookId <= 0) {
                response.sendRedirect(
                        request.getContextPath()
                        + "/admin/books.jsp?deleteError=invalid");
                return;
            }

            boolean deleted = bookDAO.deleteBook(bookId);

            if (deleted) {
                response.sendRedirect(
                        request.getContextPath()
                        + "/admin/books.jsp?deleted=true");
            } else {
                response.sendRedirect(
                        request.getContextPath()
                        + "/admin/books.jsp?deleteError=history");
            }

        } catch (NumberFormatException e) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/admin/books.jsp?deleteError=invalid");

        } catch (SQLException e) {

            getServletContext().log("Unable to delete book.", e);

            response.sendRedirect(
                    request.getContextPath()
                    + "/admin/books.jsp?deleteError=database");
        }
    }
}
