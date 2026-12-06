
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

@WebServlet("/student/my-reservations")
public class StudentReservationsServlet extends HttpServlet {

    private final StudentLibraryDAO libraryDAO =
            new StudentLibraryDAO();

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        // Only logged-in students can view their reservations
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

            List<Map<String, Object>> reservations =
                    libraryDAO.getMyReservations(studentUserId);

            request.setAttribute("myReservations", reservations);

        } catch (SQLException | NumberFormatException e) {

            getServletContext().log(
                    "Unable to retrieve student reservations.", e);

            request.setAttribute(
                    "myReservations", Collections.emptyList());

            request.setAttribute(
                    "loadError",
                    "Unable to load reservations. Please try again.");
        }

        request.getRequestDispatcher(
                "/student/reservations.jsp")
                .forward(request, response);
    }
}

