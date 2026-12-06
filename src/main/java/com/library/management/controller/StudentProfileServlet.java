
package com.library.management.controller;

import com.library.management.dao.StudentProfileDAO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.util.Map;

@WebServlet("/student/profile")
public class StudentProfileServlet extends HttpServlet {

    private final StudentProfileDAO profileDAO =
            new StudentProfileDAO();

    private boolean isStudent(HttpServletRequest request) {

        HttpSession session = request.getSession(false);

        return session != null
                && session.getAttribute("userId") != null
                && "STUDENT".equals(session.getAttribute("role"));
    }

    // Display student profile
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

        HttpSession session = request.getSession(false);

        try {

            long userId = Long.parseLong(
                    session.getAttribute("userId").toString());

            Map<String, Object> profile =
                    profileDAO.getStudentProfile(userId);

            if (profile == null) {
                response.sendError(
                        HttpServletResponse.SC_NOT_FOUND,
                        "Student profile not found.");
                return;
            }

            request.setAttribute("profile", profile);

            request.getRequestDispatcher(
                    "/student/profile.jsp")
                    .forward(request, response);

        } catch (SQLException | NumberFormatException e) {

            getServletContext().log(
                    "Unable to load student profile.", e);

            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "Unable to load student profile.");
        }
    }

    // Save student profile changes
    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws IOException {

        String page =
                request.getContextPath() + "/student/profile";

        if (!isStudent(request)) {
            response.sendRedirect(
                    request.getContextPath() + "/login.jsp");
            return;
        }

        String fullName = request.getParameter("fullName");
        String phone = request.getParameter("phone");

        if (fullName == null || phone == null) {
            response.sendRedirect(page + "?error=invalid");
            return;
        }

        fullName = fullName.trim();
        phone = phone.trim();

        if (fullName.isEmpty()
                || fullName.length() > 150
                || !phone.matches("[0-9]{10}")) {

            response.sendRedirect(page + "?error=invalid");
            return;
        }

        HttpSession session = request.getSession(false);

        try {

            long userId = Long.parseLong(
                    session.getAttribute("userId").toString());

            boolean updated = profileDAO.updateStudentProfile(
                    userId, fullName, phone);

            if (updated) {
                response.sendRedirect(page + "?result=success");
            } else {
                response.sendRedirect(page + "?error=database");
            }

        } catch (SQLException | NumberFormatException e) {

            getServletContext().log(
                    "Unable to update student profile.", e);

            response.sendRedirect(page + "?error=database");
        }
    }
}
