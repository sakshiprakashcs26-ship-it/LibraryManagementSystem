
package com.library.management.controller;

import com.library.management.dao.UserDAO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.util.Locale;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String fullName = getValue(request, "fullName");
        String email = getValue(request, "email")
                .toLowerCase(Locale.ROOT);
        String studentId = getValue(request, "studentId");
        String phone = getValue(request, "phone");

        String password = request.getParameter("password");
        String confirmPassword =
                request.getParameter("confirmPassword");

        if (password == null) {
            password = "";
        }

        if (confirmPassword == null) {
            confirmPassword = "";
        }

        // Validate student details
        if (fullName.isEmpty() || email.isEmpty()
                || studentId.isEmpty() || phone.isEmpty()
                || password.isEmpty()
                || confirmPassword.isEmpty()) {

            showError(request, response,
                    "Please fill in all the fields.");
            return;
        }

        // Validate email
        if (!email.matches(
                "^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+$")) {

            showError(request, response,
                    "Please enter a valid email address.");
            return;
        }

        // Validate phone number
        if (!phone.matches("[0-9]{10}")) {

            showError(request, response,
                    "Phone number must contain exactly 10 digits.");
            return;
        }

        // Validate password length
        if (password.length() < 8) {

            showError(request, response,
                    "Password must contain at least 8 characters.");
            return;
        }

        // Confirm password
        if (!password.equals(confirmPassword)) {

            showError(request, response,
                    "Passwords do not match.");
            return;
        }

        // Save student details in MySQL
        try {

            boolean registered = userDAO.registerStudent(
                    fullName,
                    email,
                    studentId,
                    phone,
                    password
            );

            if (registered) {

                response.sendRedirect(
                        request.getContextPath()
                        + "/login.jsp?registered=true"
                );

            } else {

                showError(request, response,
                        "Registration failed. Please try again.");
            }

        } catch (SQLException e) {

            if ("23000".equals(e.getSQLState())) {

                showError(request, response,
                        "This email or Student ID is already registered.");

            } else {

                getServletContext().log(
                        "Student registration failed.", e
                );

                showError(request, response,
                        "Something went wrong. Please try again.");
            }
        }
    }

    private String getValue(
            HttpServletRequest request, String name) {

        String value = request.getParameter(name);

        return value == null ? "" : value.trim();
    }

    private void showError(
            HttpServletRequest request,
            HttpServletResponse response,
            String message)
            throws ServletException, IOException {

        request.setAttribute("errorMessage", message);

        request.getRequestDispatcher("/register.jsp")
                .forward(request, response);
    }
}

