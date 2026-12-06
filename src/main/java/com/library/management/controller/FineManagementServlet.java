
package com.library.management.controller;

import com.library.management.dao.FineDAO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.Collections;
import java.util.List;
import java.util.Map;

@WebServlet("/admin/fines")
public class FineManagementServlet extends HttpServlet {

    private final FineDAO fineDAO = new FineDAO();

    // Check Admin permission
    private boolean isAdmin(HttpServletRequest request) {

        HttpSession session = request.getSession(false);

        return session != null
                && session.getAttribute("userId") != null
                && "ADMIN".equals(session.getAttribute("role"));
    }

    // Display fine records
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

            List<Map<String, Object>> fines =
                    fineDAO.getAllFines();

            BigDecimal totalUnpaid =
                    fineDAO.getTotalUnpaidAmount();

            request.setAttribute("fines", fines);
            request.setAttribute("totalUnpaid", totalUnpaid);

        } catch (SQLException e) {

            getServletContext().log(
                    "Unable to retrieve fine records.", e);

            request.setAttribute(
                    "fines", Collections.emptyList());

            request.setAttribute(
                    "totalUnpaid", BigDecimal.ZERO);

            request.setAttribute(
                    "loadError",
                    "Unable to load fine records. Please try again.");
        }

        request.getRequestDispatcher("/admin/fines.jsp")
                .forward(request, response);
    }

    // Mark fine as paid
    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws IOException {

        if (!isAdmin(request)) {
            response.sendRedirect(
                    request.getContextPath() + "/login.jsp");
            return;
        }

        String page = request.getContextPath() + "/admin/fines";

        try {

            HttpSession session = request.getSession(false);

            long fineId = Long.parseLong(
                    request.getParameter("fineId"));

            long adminId = Long.parseLong(
                    session.getAttribute("userId").toString());

            boolean updated =
                    fineDAO.markFinePaid(fineId, adminId);

            if (updated) {
                response.sendRedirect(page + "?result=success");
            } else {
                response.sendRedirect(page + "?error=not-payable");
            }

        } catch (NumberFormatException e) {

            response.sendRedirect(page + "?error=invalid");

        } catch (SQLException e) {

            getServletContext().log(
                    "Unable to update fine payment.", e);

            response.sendRedirect(page + "?error=database");
        }
    }
}

