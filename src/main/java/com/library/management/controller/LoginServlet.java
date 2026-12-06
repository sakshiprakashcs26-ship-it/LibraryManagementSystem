
package com.library.management.controller;

import com.library.management.dao.LoginDAO;
import com.library.management.dao.LoginDAO.AuthenticatedUser;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.util.Locale;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private final LoginDAO loginDAO = new LoginDAO();

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String role = request.getParameter("role");

        if (email == null || password == null || role == null) {
            showError(request, response,
                    "Please enter all login details.");
            return;
        }

        email = email.trim().toLowerCase(Locale.ROOT);
        role = role.trim().toUpperCase(Locale.ROOT);

        if (email.isEmpty() || password.isEmpty()
                || !(role.equals("ADMIN") || role.equals("STUDENT"))) {

            showError(request, response,
                    "Please enter valid login details.");
            return;
        }

        try {

            AuthenticatedUser user =
                    loginDAO.authenticate(email, password, role);

            if (user == null) {
                showError(request, response,
                        "Incorrect email, password, or account role.");
                return;
            }

            // Create a secure session after successful authentication
            HttpSession session = request.getSession(true);

            request.changeSessionId();

            session.setAttribute("userId", user.getUserId());
            session.setAttribute("fullName", user.getFullName());
            session.setAttribute("email", user.getEmail());
            session.setAttribute("role", user.getRole());

            session.setMaxInactiveInterval(30 * 60);

            // Redirect according to the user's role
            if ("ADMIN".equals(user.getRole())) {

                response.sendRedirect(
                        request.getContextPath()
                        + "/admin/dashboard"
                );

            } else {

                response.sendRedirect(
                        request.getContextPath()
                        + "/student/dashboard"
                );
            }

        } catch (SQLException e) {

            getServletContext().log("Login failed.", e);

            showError(request, response,
                    "Unable to process login. Please try again.");
        }
    }

    private void showError(
            HttpServletRequest request,
            HttpServletResponse response,
            String message)
            throws ServletException, IOException {

        request.setAttribute("errorMessage", message);

        request.getRequestDispatcher("/login.jsp")
                .forward(request, response);
    }
}
