
package com.library.management.controller;

import com.library.management.dao.NotificationDAO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import java.util.Map;

@WebServlet("/student/notifications")
public class StudentNotificationServlet extends HttpServlet {

    private final NotificationDAO notificationDAO = new NotificationDAO();

    private Long getStudentId(HttpServletRequest request,
                              HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);

        if (session == null
                || session.getAttribute("userId") == null
                || !"STUDENT".equals(session.getAttribute("role"))) {

            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return null;
        }

        try {
            return Long.parseLong(
                    session.getAttribute("userId").toString());
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return null;
        }
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        Long studentId = getStudentId(request, response);

        if (studentId == null) {
            return;
        }

        try {
            List<Map<String, Object>> notifications =
                    notificationDAO.getNotifications(studentId);

            int unreadCount =
                    notificationDAO.getUnreadCount(studentId);

            request.setAttribute("notifications", notifications);
            request.setAttribute("unreadCount", unreadCount);

            request.getRequestDispatcher(
                    "/student/notifications.jsp")
                    .forward(request, response);

        } catch (SQLException e) {
            getServletContext().log(
                    "Unable to load student notifications.", e);

            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "Unable to load notifications.");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        Long studentId = getStudentId(request, response);

        if (studentId == null) {
            return;
        }

        String action = request.getParameter("action");

        try {
            if ("markRead".equals(action)) {

                long notificationId = Long.parseLong(
                        request.getParameter("notificationId"));

                notificationDAO.markAsRead(notificationId, studentId);

            } else if ("markAllRead".equals(action)) {

                notificationDAO.markAllAsRead(studentId);

            } else {
                response.sendError(
                        HttpServletResponse.SC_BAD_REQUEST,
                        "Invalid notification action.");
                return;
            }

            response.sendRedirect(
                    request.getContextPath() + "/student/notifications");

        } catch (NumberFormatException e) {
            response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Invalid notification ID.");

        } catch (SQLException e) {
            getServletContext().log(
                    "Unable to update notification.", e);

            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "Unable to update notification.");
        }
    }
}
