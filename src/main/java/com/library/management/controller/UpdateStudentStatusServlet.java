
package com.library.management.controller;

import com.library.management.dao.UserDAO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/admin/update-student-status")
public class UpdateStudentStatusServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    // Allow only Admin accounts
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

        String idText = request.getParameter("userId");
        String status = request.getParameter("status");

        try {
            long userId = Long.parseLong(idText);

            if (userId <= 0
                    || (!"ACTIVE".equals(status)
                    && !"BLOCKED".equals(status))) {

                response.sendRedirect(
                        request.getContextPath()
                        + "/admin/manage-students?error=invalid");
                return;
            }

            boolean updated =
                    userDAO.updateStudentStatus(userId, status);

            String result = updated ? "success" : "notfound";

            response.sendRedirect(
                    request.getContextPath()
                    + "/admin/manage-students?result=" + result);

        } catch (NumberFormatException e) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/admin/manage-students?error=invalid");

        } catch (SQLException e) {

            getServletContext().log(
                    "Unable to update student account status.", e);

            response.sendRedirect(
                    request.getContextPath()
                    + "/admin/manage-students?error=database");
        }
    }
}

