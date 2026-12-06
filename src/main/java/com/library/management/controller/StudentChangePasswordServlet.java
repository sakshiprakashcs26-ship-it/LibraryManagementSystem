package com.library.management.controller;

import java.io.IOException;
import java.sql.SQLException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.library.management.dao.StudentPasswordDAO;

@WebServlet("/student/change-password")
public class StudentChangePasswordServlet extends HttpServlet {

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null ||
            !"STUDENT".equals(session.getAttribute("role"))) {

            response.sendRedirect(
                    request.getContextPath() + "/login.jsp");
            return;
        }

        request.getRequestDispatcher(
                "/student/change-password.jsp").forward(request, response);
    }

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null ||
            !"STUDENT".equals(session.getAttribute("role"))) {

            response.sendRedirect(
                    request.getContextPath() + "/login.jsp");
            return;
        }

        long userId = ((Number) session.getAttribute("userId")).longValue();

        String currentPassword =
                request.getParameter("currentPassword");

        String newPassword =
                request.getParameter("newPassword");

        String confirmPassword =
                request.getParameter("confirmPassword");

        String status;

        if (currentPassword == null ||
            newPassword == null ||
            confirmPassword == null) {

            status = "error";

        } else if (!newPassword.equals(confirmPassword)) {

            status = "mismatch";

        } else if (newPassword.length() < 8) {

            status = "weak";

        } else if (newPassword.equals(currentPassword)) {

            status = "same";

        } else {

            try {
                boolean updated = StudentPasswordDAO.changePassword(
                        userId, currentPassword, newPassword);

                status = updated ? "success" : "incorrect";

            } catch (SQLException e) {

                getServletContext().log(
                        "Student password update failed", e);

                status = "error";
            }
        }

        response.sendRedirect(
                request.getContextPath()
                + "/student/change-password?status=" + status);
    }
}