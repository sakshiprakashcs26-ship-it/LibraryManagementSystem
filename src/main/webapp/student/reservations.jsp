
<%@ page contentType="text/html;charset=UTF-8" language="java"
    import="java.util.List,java.util.Map" %>

<%!
    private String escapeHtml(Object value) {
        if (value == null) return "—";

        return value.toString()
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
%>

<%
    if (session.getAttribute("userId") == null
            || !"STUDENT".equals(session.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    if (request.getAttribute("myReservations") == null
            && request.getAttribute("loadError") == null) {
        response.sendRedirect(
                request.getContextPath() + "/student/my-reservations");
        return;
    }

    List<Map<String, Object>> myReservations =
            (List<Map<String, Object>>) request.getAttribute("myReservations");

    String loadError = (String) request.getAttribute("loadError");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Reservations | Libra</title>

    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Segoe UI', Arial, sans-serif;
        }

        body {
            background: #f4f6fb;
            color: #17233f;
        }

        header {
            background: #101d3a;
            color: white;
            padding: 22px 7%;
        }

        header h2 {
            color: #e8bd63;
        }

        .container {
            max-width: 1200px;
            margin: 40px auto;
            padding: 0 20px;
        }

        .top-section {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 15px;
            margin-bottom: 25px;
        }

        h1 {
            color: #101d3a;
            margin-bottom: 8px;
        }

        .subtitle {
            color: #777;
        }

        .back-btn {
            background: #101d3a;
            color: white;
            padding: 12px 20px;
            border-radius: 7px;
            text-decoration: none;
        }

        .table-container {
            background: white;
            padding: 20px;
            border-radius: 12px;
            overflow-x: auto;
            box-shadow: 0 5px 18px rgba(0,0,0,0.05);
        }

        table {
            width: 100%;
            min-width: 850px;
            border-collapse: collapse;
        }

        th, td {
            padding: 16px 12px;
            text-align: left;
            border-bottom: 1px solid #edf0f5;
        }

        th {
            background: #101d3a;
            color: white;
        }

        tr:hover {
            background: #f8f9fc;
        }

        .status {
            display: inline-block;
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: bold;
        }

        .pending {
            background: #fff3d8;
            color: #946515;
        }

        .available {
            background: #e3f6eb;
            color: #21834b;
        }

        .collected {
            background: #e5edff;
            color: #315caa;
        }

        .cancelled, .expired {
            background: #fdeaea;
            color: #c04444;
        }

        .empty {
            text-align: center;
            color: #888;
            padding: 35px;
        }

        .error {
            background: #fdeaea;
            color: #c04444;
            padding: 14px;
            border-radius: 7px;
            margin-bottom: 20px;
        }

        @media(max-width: 600px) {
            .top-section {
                align-items: flex-start;
                flex-direction: column;
            }
        }
    </style>
</head>

<body>

<header>
    <h2>LIBRA | Student Portal</h2>
</header>

<div class="container">

    <div class="top-section">
        <div>
            <h1>My Reservations</h1>
            <p class="subtitle">
                Track your reserved books and collection deadlines.
            </p>
        </div>

        <a href="student-dashboard.jsp" class="back-btn">
            Back to Dashboard
        </a>
    </div>

    <% if (loadError != null) { %>
        <div class="error">
            <%= escapeHtml(loadError) %>
        </div>
    <% } %>

    <div class="table-container">

        <table>

            <thead>
                <tr>
                    <th>Reservation ID</th>
                    <th>Book Title</th>
                    <th>Reservation Date</th>
                    <th>Available Date</th>
                    <th>Collection Expiry</th>
                    <th>Status</th>
                </tr>
            </thead>

            <tbody>

                <% if (myReservations == null || myReservations.isEmpty()) { %>

                    <tr>
                        <td colspan="6" class="empty">
                            You have no reservations currently.
                            Your reserved books will appear here.
                        </td>
                    </tr>

                <% } else { %>

                    <% for (Map<String, Object> reservation : myReservations) {

                        String status = String.valueOf(
                                reservation.get("status"));

                        String statusClass;

                        switch (status) {
                            case "PENDING":
                                statusClass = "pending";
                                break;
                            case "AVAILABLE":
                                statusClass = "available";
                                break;
                            case "COLLECTED":
                                statusClass = "collected";
                                break;
                            case "CANCELLED":
                                statusClass = "cancelled";
                                break;
                            case "EXPIRED":
                                statusClass = "expired";
                                break;
                            default:
                                statusClass = "pending";
                        }
                    %>

                        <tr>

                            <td>
                                <%= escapeHtml(reservation.get("reservationId")) %>
                            </td>

                            <td>
                                <strong>
                                    <%= escapeHtml(reservation.get("bookTitle")) %>
                                </strong>
                            </td>

                            <td>
                                <%= escapeHtml(reservation.get("reservationDate")) %>
                            </td>

                            <td>
                                <%= escapeHtml(reservation.get("availableAt")) %>
                            </td>

                            <td>
                                <%= escapeHtml(reservation.get("expiresAt")) %>
                            </td>

                            <td>
                                <span class="status <%= statusClass %>">
                                    <%= escapeHtml(status) %>
                                </span>
                            </td>

                        </tr>

                    <% } %>

                <% } %>

            </tbody>

        </table>

    </div>

</div>

</body>
</html>
