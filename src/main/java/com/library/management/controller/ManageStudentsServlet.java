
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
import java.util.Collections;
import java.util.List;
import java.util.Map;

@WebServlet("/admin/manage-students")
public class ManageStudentsServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    // Allow only Admin accounts
    private boolean isAdmin(HttpServletRequest request) {

        HttpSession session = request.getSession(false);

        return session != null
                && session.getAttribute("userId") != null
                && "ADMIN".equals(session.getAttribute("role"));
    }

    // Display all registered students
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

            List<Map<String, Object>> students =
                    userDAO.getAllStudents();

            request.setAttribute("students", students);

        } catch (SQLException e) {

            getServletContext().log(
                    "Unable to retrieve student records.", e);

            request.setAttribute(
                    "students", Collections.emptyList());

            request.setAttribute(
                    "errorMessage",
                    "Unable to load students. Please try again.");
        }

        request.getRequestDispatcher(
                "/admin/manage-students.jsp")
                .forward(request, response);
    }
}

