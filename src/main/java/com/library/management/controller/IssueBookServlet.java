

package com.library.management.controller;

import com.library.management.dao.IssueBookDAO;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;

@WebServlet("/admin/issue-book")
public class IssueBookServlet extends HttpServlet {

    private final IssueBookDAO issueBookDAO = new IssueBookDAO();

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response) throws IOException {

        String page = request.getContextPath()
                + "/admin/issue-books.jsp";

        HttpSession session = request.getSession(false);

        // Admin-only access
        if (session == null
                || session.getAttribute("userId") == null
                || !"ADMIN".equals(session.getAttribute("role"))) {

            response.sendRedirect(
                    request.getContextPath() + "/login.jsp");
            return;
        }

        try {

            String studentId = request.getParameter("studentId");
            String bookIdText = request.getParameter("bookId");
            String issueDateText = request.getParameter("issueDate");
            String dueDateText = request.getParameter("dueDate");

            long bookId = Long.parseLong(bookIdText);
            long issuedBy = Long.parseLong(
                    session.getAttribute("userId").toString());

            LocalDate issueDate = LocalDate.parse(issueDateText);
            LocalDate dueDate = LocalDate.parse(dueDateText);

            if (!dueDate.isAfter(issueDate)) {
                throw new IllegalArgumentException("invalid-date");
            }

            issueBookDAO.issueBook(
                    studentId, bookId, issuedBy, issueDate, dueDate);

            response.sendRedirect(page + "?result=success");

        } catch (DateTimeParseException | NumberFormatException e) {

            response.sendRedirect(page + "?error=invalid-input");

        } catch (IllegalArgumentException e) {

            String code = e.getMessage();

            if (!"student-not-found".equals(code)
                    && !"book-not-found".equals(code)
                    && !"no-copies".equals(code)
                    && !"invalid-date".equals(code)
                    && !"invalid-input".equals(code)) {

                code = "invalid-input";
            }

            response.sendRedirect(page + "?error=" + code);

        } catch (SQLException e) {

            getServletContext().log("Unable to issue book.", e);

            response.sendRedirect(page + "?error=database");
        }
    }
}
