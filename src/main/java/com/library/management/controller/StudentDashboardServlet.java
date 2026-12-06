
package com.library.management.controller;

import com.library.management.dao.StudentDashboardDAO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.util.Map;

@WebServlet("/student/dashboard")
public class StudentDashboardServlet extends HttpServlet {

    private final StudentDashboardDAO dashboardDAO =
            new StudentDashboardDAO();

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        // Check student login and role
        if (session == null
                || session.getAttribute("userId") == null
                || !"STUDENT".equals(session.getAttribute("role"))) {

            response.sendRedirect(
                    request.getContextPath() + "/login.jsp");
            return;
        }

        try {

            long studentId = Long.parseLong(
                    session.getAttribute("userId").toString());

            // Get live dashboard statistics
            Map<String, Object> stats =
                    dashboardDAO.getDashboardStats(studentId);

            request.setAttribute("stats", stats);

            // Forward to student dashboard
            request.getRequestDispatcher(
                    "/student/student-dashboard.jsp")
                    .forward(request, response);

        } catch (SQLException | NumberFormatException e) {

            getServletContext().log(
                    "Unable to load student dashboard statistics.", e);

            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "Unable to load dashboard statistics.");
        }
    }
}
