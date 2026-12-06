
package com.library.management.controller;

import com.library.management.dao.BookReturnDAO;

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

@WebServlet("/admin/returns")
public class BookReturnServlet extends HttpServlet {

    private final BookReturnDAO returnDAO = new BookReturnDAO();

    private boolean isAdmin(HttpServletRequest request) {

        HttpSession session = request.getSession(false);

        return session != null
                && session.getAttribute("userId") != null
                && "ADMIN".equals(session.getAttribute("role"));
    }

    // Display issued books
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

            List<Map<String, Object>> issuedBooks =
                    returnDAO.getIssuedBooks();

            request.setAttribute("issuedBooks", issuedBooks);

        } catch (SQLException e) {

            getServletContext().log(
                    "Unable to load issued books.", e);

            request.setAttribute(
                    "issuedBooks", Collections.emptyList());

            request.setAttribute(
                    "loadError",
                    "Unable to load issued books. Please try again.");
        }

        request.getRequestDispatcher("/admin/returns.jsp")
                .forward(request, response);
    }

    // Process a book return
    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws IOException {

        if (!isAdmin(request)) {
            response.sendRedirect(
                    request.getContextPath() + "/login.jsp");
            return;
        }

        String page = request.getContextPath() + "/admin/returns";

        try {

            String transactionText =
                    request.getParameter("transactionId");

            long transactionId = Long.parseLong(transactionText);

            returnDAO.returnBook(transactionId);

            response.sendRedirect(page + "?result=success");

        } catch (NumberFormatException e) {

            response.sendRedirect(page + "?error=invalid");

        } catch (IllegalArgumentException e) {

            String code = "already-returned".equals(e.getMessage())
                    ? "already-returned" : "not-found";

            response.sendRedirect(page + "?error=" + code);

        } catch (SQLException e) {

            getServletContext().log(
                    "Unable to process book return.", e);

            response.sendRedirect(page + "?error=database");
        }
    }
}

