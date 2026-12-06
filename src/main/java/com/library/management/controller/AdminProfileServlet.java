
package com.library.management.controller;

import java.io.IOException;
import java.sql.SQLException;
import java.util.Map;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.library.management.dao.AdminProfileDAO;

@WebServlet("/admin/profile")
public class AdminProfileServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null ||
            !"ADMIN".equals(session.getAttribute("role"))) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        long userId = ((Number) session.getAttribute("userId")).longValue();

        try {
            Map<String, Object> profile =
                    AdminProfileDAO.getAdminProfile(userId);

            if (profile == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }

            request.setAttribute("profile", profile);
            request.getRequestDispatcher("/admin/profile.jsp")
                   .forward(request, response);

        } catch (SQLException e) {
            getServletContext().log("Unable to load admin profile", e);
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null ||
            !"ADMIN".equals(session.getAttribute("role"))) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        long userId = ((Number) session.getAttribute("userId")).longValue();

        String fullName = request.getParameter("fullName");
        String phone = request.getParameter("phone");

        String status = "error";

        if (fullName != null && phone != null &&
            !fullName.trim().isEmpty() &&
            fullName.trim().length() <= 150 &&
            phone.matches("[0-9]{10}")) {

            try {
                boolean updated = AdminProfileDAO.updateAdminProfile(
                        userId, fullName.trim(), phone);

                if (updated) {
                    status = "success";
                }
            } catch (SQLException e) {
                getServletContext().log("Unable to update admin profile", e);
            }
        }

        response.sendRedirect(request.getContextPath()
                + "/admin/profile?status=" + status);
    }
}
