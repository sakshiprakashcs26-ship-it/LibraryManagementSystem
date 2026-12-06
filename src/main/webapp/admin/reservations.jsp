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
            || !"ADMIN".equals(session.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    if (request.getAttribute("reservations") == null
            && request.getAttribute("loadError") == null) {
        response.sendRedirect(
                request.getContextPath() + "/admin/reservations");
        return;
    }

    List<Map<String, Object>> reservations =
            (List<Map<String, Object>>) request.getAttribute("reservations");

    String loadError = (String) request.getAttribute("loadError");
    String result = request.getParameter("result");
    String error = request.getParameter("error");

    String errorMessage = null;

    if ("invalid-input".equals(error)) {
        errorMessage = "Please enter valid reservation details and a due date.";
    } else if ("reservation-not-pending".equals(error)) {
        errorMessage = "This reservation is no longer pending.";
    } else if ("reservation-not-active".equals(error)) {
        errorMessage = "This reservation is no longer active.";
    } else if ("reservation-not-found".equals(error)) {
        errorMessage = "Reservation not found.";
    } else if ("reservation-not-available".equals(error)) {
        errorMessage = "Only available reservations can be collected.";
    } else if ("reservation-expired".equals(error)) {
        errorMessage = "This reservation has expired.";
    } else if ("student-inactive".equals(error)) {
        errorMessage = "The student account is not active.";
    } else if ("book-not-found".equals(error)) {
        errorMessage = "The book could not be found.";
    } else if ("no-copies".equals(error)) {
        errorMessage = "No copies of this book are currently available.";
    } else if ("database".equals(error)) {
        errorMessage = "A database error occurred. Please try again.";
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Manage Reservations | Libra</title>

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
            max-width: 1400px;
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

        .search-box, .table-container {
            background: white;
            padding: 20px;
            border-radius: 12px;
            margin-bottom: 25px;
            box-shadow: 0 5px 18px rgba(0,0,0,0.05);
        }

        .search-box input {
            width: 100%;
            padding: 14px;
            border: 1px solid #d5dbea;
            border-radius: 7px;
            font-size: 15px;
        }

        .table-container {
            overflow-x: auto;
        }

        table {
            width: 100%;
            min-width: 1450px;
            border-collapse: collapse;
        }

        th, td {
            padding: 14px 12px;
            text-align: left;
            border-bottom: 1px solid #edf0f5;
            vertical-align: middle;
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

        .action-form {
            display: flex;
            flex-direction: column;
            gap: 8px;
            min-width: 145px;
        }

        .action-form button {
            border: none;
            border-radius: 6px;
            padding: 9px 12px;
            color: white;
            cursor: pointer;
            font-size: 12px;
            font-weight: 600;
        }

        .available-btn {
            background: #21834b;
        }

        .collect-btn {
            background: #315caa;
        }

        .cancel-btn {
            background: #c04444;
        }

        .expire-btn {
            background: #777;
        }

        .action-form input[type="date"] {
            padding: 8px;
            border: 1px solid #d5dbea;
            border-radius: 6px;
            font-size: 12px;
        }

        .done-text {
            color: #777;
            font-size: 13px;
        }

        .empty {
            text-align: center;
            color: #888;
            padding: 35px;
        }

        .error, .success {
            padding: 14px;
            border-radius: 7px;
            margin-bottom: 20px;
        }

        .error {
            background: #fdeaea;
            color: #c04444;
        }

        .success {
            background: #e3f6eb;
            color: #21834b;
        }

        .note {
            color: #666;
            font-size: 13px;
            margin: 0 0 18px;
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
    <h2>LIBRA | Admin Panel</h2>
</header>

<div class="container">

    <div class="top-section">
        <div>
            <h1>Manage Reservations</h1>
            <p class="subtitle">
                Review student reservations and manage their status.
            </p>
        </div>

        <a href="<%= request.getContextPath() %>/admin/admin-dashboard.jsp"
           class="back-btn">
            Back to Dashboard
        </a>
    </div>

    <% if ("success".equals(result)) { %>
        <div class="success">
            Reservation updated successfully.
        </div>
    <% } %>

    <% if (errorMessage != null) { %>
        <div class="error">
            <%= escapeHtml(errorMessage) %>
        </div>
    <% } %>

    <% if (loadError != null) { %>
        <div class="error">
            <%= escapeHtml(loadError) %>
        </div>
    <% } %>

    <div class="search-box">
        <input type="text"
               id="searchInput"
               placeholder="Search by Reservation ID, Student ID or Book..."
               oninput="searchReservations()">
    </div>

    <div class="table-container">

        <p class="note">
            To collect a book, select a due date and click Collect Book.
        </p>

        <table id="reservationsTable">

            <thead>
                <tr>
                    <th>Reservation ID</th>
                    <th>Student ID</th>
                    <th>Student Name</th>
                    <th>Book ID</th>
                    <th>Book Title</th>
                    <th>Reservation Date</th>
                    <th>Available Date</th>
                    <th>Expiry Date</th>
                    <th>Status</th>
                    <th>Actions</th>
                </tr>
            </thead>

            <tbody>

            <% if (reservations == null || reservations.isEmpty()) { %>

                <tr>
                    <td colspan="10" class="empty">
                        No reservations to display yet.
                    </td>
                </tr>

            <% } else { %>

                <% for (Map<String, Object> reservation : reservations) {

                    String status = String.valueOf(
                            reservation.get("status"));

                    String statusClass = status.toLowerCase();
                %>

                    <tr>

                        <td>
                            <%= escapeHtml(reservation.get("reservationId")) %>
                        </td>

                        <td>
                            <%= escapeHtml(reservation.get("studentId")) %>
                        </td>

                        <td>
                            <strong>
                                <%= escapeHtml(reservation.get("studentName")) %>
                            </strong>
                        </td>

                        <td>
                            <%= escapeHtml(reservation.get("bookId")) %>
                        </td>

                        <td>
                            <%= escapeHtml(reservation.get("bookTitle")) %>
                        </td>

                        <td>
                            <%= escapeHtml(reservation.get("reservedAt")) %>
                        </td>

                        <td>
                            <%= escapeHtml(reservation.get("availableAt")) %>
                        </td>

                        <td>
                            <%= escapeHtml(reservation.get("expiresAt")) %>
                        </td>

                        <td>
                            <span class="status <%= escapeHtml(statusClass) %>">
                                <%= escapeHtml(status) %>
                            </span>
                        </td>

                        <td>

                            <% if ("PENDING".equals(status)) { %>

                                <form class="action-form"
                                      method="post"
                                      action="<%= request.getContextPath() %>/admin/reservations">

                                    <input type="hidden" name="reservationId"
                                           value="<%= reservation.get("reservationId") %>">

                                    <input type="hidden" name="action"
                                           value="AVAILABLE">

                                    <button type="submit" class="available-btn">
                                        Mark Available
                                    </button>
                                </form>

                            <% } else if ("AVAILABLE".equals(status)) { %>

                                <form class="action-form"
                                      method="post"
                                      action="<%= request.getContextPath() %>/admin/reservations">

                                    <input type="hidden" name="reservationId"
                                           value="<%= reservation.get("reservationId") %>">

                                    <input type="hidden" name="action"
                                           value="COLLECTED">

                                    <label>Due date</label>

                                    <input type="date"
                                           name="dueDate"
                                           min="<%= java.time.LocalDate.now().plusDays(1) %>"
                                           required>

                                    <button type="submit"
                                            class="collect-btn"
                                            onclick="return confirm('Confirm that this student is collecting the book?')">
                                        Collect Book
                                    </button>
                                </form>

                            <% } else { %>

                                <span class="done-text">No actions</span>

                            <% } %>

                            <% if ("PENDING".equals(status)
                                    || "AVAILABLE".equals(status)) { %>

                                <form class="action-form"
                                      method="post"
                                      action="<%= request.getContextPath() %>/admin/reservations"
                                      onsubmit="return confirm('Are you sure you want to cancel this reservation?')">

                                    <input type="hidden" name="reservationId"
                                           value="<%= reservation.get("reservationId") %>">

                                    <input type="hidden" name="action"
                                           value="CANCELLED">

                                    <button type="submit" class="cancel-btn">
                                        Cancel
                                    </button>
                                </form>

                                <form class="action-form"
                                      method="post"
                                      action="<%= request.getContextPath() %>/admin/reservations"
                                      onsubmit="return confirm('Mark this reservation as expired?')">

                                    <input type="hidden" name="reservationId"
                                           value="<%= reservation.get("reservationId") %>">

                                    <input type="hidden" name="action"
                                           value="EXPIRED">

                                    <button type="submit" class="expire-btn">
                                        Mark Expired
                                    </button>
                                </form>

                            <% } %>

                        </td>

                    </tr>

                <% } %>

            <% } %>

            </tbody>
        </table>
    </div>
</div>

<script>
    function searchReservations() {

        const input = document.getElementById("searchInput")
            .value.toLowerCase();

        const rows = document.querySelectorAll(
            "#reservationsTable tbody tr"
        );

        rows.forEach(function(row) {
            row.style.display =
                row.innerText.toLowerCase().includes(input) ? "" : "none";
        });
    }
</script>

</body>
</html>