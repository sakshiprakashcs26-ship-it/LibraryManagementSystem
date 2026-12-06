package com.library.management.controller;

import com.library.management.dao.ReservationDAO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.Collections;
import java.util.List;
import java.util.Map;

@WebServlet("/admin/reservations")
public class ManageReservationsServlet extends HttpServlet {

    private final ReservationDAO reservationDAO = new ReservationDAO();

    private boolean isAdmin(HttpServletRequest request) {

        HttpSession session = request.getSession(false);

        return session != null
                && session.getAttribute("userId") != null
                && "ADMIN".equals(session.getAttribute("role"));
    }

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
            List<Map<String, Object>> reservations =
                    reservationDAO.getAllReservations();

            request.setAttribute("reservations", reservations);

        } catch (SQLException e) {

            getServletContext().log(
                    "Unable to retrieve reservations.", e);

            request.setAttribute(
                    "reservations", Collections.emptyList());

            request.setAttribute(
                    "loadError",
                    "Unable to load reservations. Please try again.");
        }

        request.getRequestDispatcher("/admin/reservations.jsp")
                .forward(request, response);
    }

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws IOException {

        String context = request.getContextPath();

        if (!isAdmin(request)) {
            response.sendRedirect(context + "/login.jsp");
            return;
        }

        try {
            String action = request.getParameter("action");
            String reservationText =
                    request.getParameter("reservationId");

            long reservationId = Long.parseLong(reservationText);

            if (reservationId <= 0) {
                throw new IllegalArgumentException("invalid-input");
            }

            if ("AVAILABLE".equals(action)) {

                reservationDAO.markAvailable(reservationId);

            } else if ("CANCELLED".equals(action)
                    || "EXPIRED".equals(action)) {

                reservationDAO.updateReservationStatus(
                        reservationId, action);

            } else if ("COLLECTED".equals(action)) {

                HttpSession session = request.getSession(false);

                long adminId = Long.parseLong(
                        session.getAttribute("userId").toString());

                LocalDate dueDate = LocalDate.parse(
                        request.getParameter("dueDate"));

                reservationDAO.collectReservation(
                        reservationId, adminId, dueDate);

            } else {
                throw new IllegalArgumentException("invalid-input");
            }

            response.sendRedirect(
                    context + "/admin/reservations?result=success");

        } catch (DateTimeParseException | NumberFormatException e) {

            response.sendRedirect(
                    context + "/admin/reservations?error=invalid-input");

        } catch (IllegalArgumentException e) {

            String code = e.getMessage();

            if (code == null || !code.matches(
                    "reservation-not-pending|reservation-not-active"
                    + "|reservation-not-found|reservation-not-available"
                    + "|reservation-expired|student-inactive"
                    + "|book-not-found|no-copies|invalid-input")) {
                code = "invalid-input";
            }

            response.sendRedirect(
                    context + "/admin/reservations?error=" + code);

        } catch (SQLException e) {

            getServletContext().log(
                    "Unable to update reservation.", e);

            response.sendRedirect(
                    context + "/admin/reservations?error=database");
        }
    }
}