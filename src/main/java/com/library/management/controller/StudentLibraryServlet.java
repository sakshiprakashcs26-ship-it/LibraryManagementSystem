
package com.library.management.controller;

import com.library.management.dao.StudentLibraryDAO;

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

@WebServlet(urlPatterns = {
        "/student/library-books",
        "/student/search-books"
})
public class StudentLibraryServlet extends HttpServlet {

    private final StudentLibraryDAO libraryDAO =
            new StudentLibraryDAO();

    // Check whether the logged-in user is a Student
    private boolean isStudent(HttpServletRequest request) {

        HttpSession session = request.getSession(false);

        return session != null
                && session.getAttribute("userId") != null
                && "STUDENT".equals(session.getAttribute("role"));
    }

    // Search and display books
    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        if (!isStudent(request)) {
            response.sendRedirect(
                    request.getContextPath() + "/login.jsp");
            return;
        }

        String keyword = request.getParameter("keyword");
        String category = request.getParameter("category");

        if (keyword == null) {
            keyword = "";
        }

        if (category == null) {
            category = "";
        }

        try {

            List<Map<String, Object>> books =
                    libraryDAO.searchBooks(keyword, category);

            request.setAttribute("books", books);

        } catch (SQLException e) {

            getServletContext().log(
                    "Unable to search books.", e);

            request.setAttribute(
                    "books", Collections.emptyList());

            request.setAttribute(
                    "loadError",
                    "Unable to load books. Please try again.");
        }

        request.setAttribute("keyword", keyword);
        request.setAttribute("category", category);

        request.getRequestDispatcher(
                "/student/search-books.jsp")
                .forward(request, response);
    }

    // Reserve a selected book
    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws IOException {

        if (!isStudent(request)) {
            response.sendRedirect(
                    request.getContextPath() + "/login.jsp");
            return;
        }

        String page = request.getContextPath()
                + "/student/library-books";

        try {

            HttpSession session = request.getSession(false);

            long studentUserId = Long.parseLong(
                    session.getAttribute("userId").toString());

            long bookId = Long.parseLong(
                    request.getParameter("bookId"));

            libraryDAO.createReservation(
                    studentUserId, bookId);

            response.sendRedirect(
                    page + "?result=success");

        } catch (NumberFormatException e) {

            response.sendRedirect(
                    page + "?error=invalid");

        } catch (IllegalArgumentException e) {

            String errorCode = e.getMessage();

            if (!"duplicate".equals(errorCode)
                    && !"book-not-found".equals(errorCode)
                    && !"inactive".equals(errorCode)
                    && !"invalid".equals(errorCode)) {

                errorCode = "invalid";
            }

            response.sendRedirect(
                    page + "?error=" + errorCode);

        } catch (SQLException e) {

            getServletContext().log(
                    "Unable to create book reservation.", e);

            response.sendRedirect(
                    page + "?error=database");
        }
    }
}
