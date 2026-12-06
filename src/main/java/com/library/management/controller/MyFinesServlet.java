
package com.library.management.controller;

import com.library.management.dao.StudentFineDAO;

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

@WebServlet("/student/my-fines")
public class MyFinesServlet extends HttpServlet {

    private final StudentFineDAO fineDAO = new StudentFineDAO();

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        // Only logged-in students can view their fines
        if (session == null
                || session.getAttribute("userId") == null
                || !"STUDENT".equals(session.getAttribute("role"))) {

            response.sendRedirect(
                    request.getContextPath() + "/login.jsp");
            return;
        }

        try {

            long studentUserId = Long.parseLong(
                    session.getAttribute("userId").toString());

            List<Map<String, Object>> fines =
                    fineDAO.getMyFines(studentUserId);

            BigDecimal totalUnpaid =
                    fineDAO.getMyTotalUnpaid(studentUserId);

            request.setAttribute("myFines", fines);
            request.setAttribute("totalUnpaid", totalUnpaid);

        } catch (SQLException | NumberFormatException e) {

            getServletContext().log(
                    "Unable to retrieve student fine records.", e);

            request.setAttribute(
                    "myFines", Collections.emptyList());

            request.setAttribute(
                    "totalUnpaid", BigDecimal.ZERO);

            request.setAttribute(
                    "loadError",
                    "Unable to load your fines. Please try again.");
        }

        request.getRequestDispatcher(
                "/student/my-fines.jsp")
                .forward(request, response);
    }
}
