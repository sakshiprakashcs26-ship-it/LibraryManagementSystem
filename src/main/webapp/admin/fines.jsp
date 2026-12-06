
<%@ page contentType="text/html;charset=UTF-8" language="java"
    import="java.util.List,java.util.Map" %>

<%!
    private String escapeHtml(Object value) {
        if (value == null) return "";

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

    if (request.getAttribute("fines") == null
            && request.getAttribute("loadError") == null) {

        response.sendRedirect(request.getContextPath() + "/admin/fines");
        return;
    }

    List<Map<String, Object>> fines =
            (List<Map<String, Object>>) request.getAttribute("fines");

    Object totalUnpaid = request.getAttribute("totalUnpaid");

    String loadError = (String) request.getAttribute("loadError");
    String result = request.getParameter("result");
    String error = request.getParameter("error");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Fine Management | Libra</title>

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
            max-width: 1250px;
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

        .summary-card {
            background: white;
            padding: 25px;
            border-radius: 12px;
            margin-bottom: 25px;
            box-shadow: 0 5px 18px rgba(0,0,0,0.05);
            border-left: 5px solid #d6a849;
        }

        .summary-card h3 {
            color: #777;
            font-size: 15px;
            margin-bottom: 10px;
        }

        .amount {
            font-size: 30px;
            font-weight: bold;
            color: #c58d28;
        }

        .rate {
            color: #888;
            font-size: 13px;
            margin-top: 8px;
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
            min-width: 1050px;
            border-collapse: collapse;
        }

        th, td {
            padding: 15px 12px;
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

        .unpaid {
            background: #ffe8e8;
            color: #c0392b;
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: bold;
        }

        .paid {
            background: #e5f7ed;
            color: #21864c;
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: bold;
        }

        .pay-btn {
            background: #d6a849;
            color: #101d3a;
            border: none;
            padding: 9px 13px;
            border-radius: 6px;
            font-weight: bold;
            cursor: pointer;
        }

        .pay-btn:hover {
            background: #c39432;
        }

        .disabled-note {
            color: #888;
            font-size: 12px;
        }

        .empty {
            text-align: center;
            color: #888;
            padding: 35px;
        }

        .message {
            padding: 14px;
            border-radius: 7px;
            margin-bottom: 20px;
        }

        .success {
            background: #e5f7ed;
            color: #21864c;
        }

        .error {
            background: #ffe8e8;
            color: #c0392b;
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
            <h1>Fine Management</h1>
            <p class="subtitle">
                View student fines and manage payment records.
            </p>
        </div>

        <a href="admin-dashboard.jsp" class="back-btn">
            Back to Dashboard
        </a>
    </div>

    <% if ("success".equals(result)) { %>
        <div class="message success">
            Fine payment successfully recorded!
        </div>
    <% } %>

    <% if ("not-payable".equals(error)) { %>
        <div class="message error">
            Payment could not be recorded. Check whether the fine is unpaid
            and the related book has been returned.
        </div>
    <% } else if ("invalid".equals(error)) { %>
        <div class="message error">
            Invalid fine record.
        </div>
    <% } else if ("database".equals(error)) { %>
        <div class="message error">
            Database error. Please try again.
        </div>
    <% } %>

    <% if (loadError != null) { %>
        <div class="message error">
            <%= escapeHtml(loadError) %>
        </div>
    <% } %>

    <div class="summary-card">
        <h3>Total Unpaid Fines</h3>

        <div class="amount">
            ₹ <%= escapeHtml(totalUnpaid) %>
        </div>

        <p class="rate">
            Fine rate: ₹5 per overdue day
        </p>
    </div>

    <div class="search-box">
        <input type="text"
               id="searchInput"
               placeholder="Search by Student ID, Name or Transaction ID..."
               oninput="searchFines()">
    </div>

    <div class="table-container">

        <table id="finesTable">

            <thead>
                <tr>
                    <th>Fine ID</th>
                    <th>Student ID</th>
                    <th>Student Name</th>
                    <th>Transaction ID</th>
                    <th>Overdue Days</th>
                    <th>Fine Amount</th>
                    <th>Book Status</th>
                    <th>Payment Status</th>
                    <th>Paid Date</th>
                    <th>Action</th>
                </tr>
            </thead>

            <tbody>

                <% if (fines == null || fines.isEmpty()) { %>

                    <tr>
                        <td colspan="10" class="empty">
                            No fine records available yet.
                        </td>
                    </tr>

                <% } else { %>

                    <% for (Map<String, Object> fine : fines) {

                        String paymentStatus =
                                String.valueOf(fine.get("paymentStatus"));

                        String bookStatus =
                                String.valueOf(fine.get("bookStatus"));

                        boolean isPaid = "PAID".equals(paymentStatus);
                        boolean isReturned = "RETURNED".equals(bookStatus);
                    %>

                        <tr>

                            <td>
                                <%= escapeHtml(fine.get("fineId")) %>
                            </td>

                            <td>
                                <%= escapeHtml(fine.get("studentId")) %>
                            </td>

                            <td>
                                <%= escapeHtml(fine.get("studentName")) %>
                            </td>

                            <td>
                                <%= escapeHtml(fine.get("transactionId")) %>
                            </td>

                            <td>
                                <%= escapeHtml(fine.get("overdueDays")) %>
                            </td>

                            <td>
                                <strong>
                                    ₹ <%= escapeHtml(fine.get("fineAmount")) %>
                                </strong>
                            </td>

                            <td>
                                <%= escapeHtml(bookStatus) %>
                            </td>

                            <td>
                                <span class="<%= isPaid ? "paid" : "unpaid" %>">
                                    <%= escapeHtml(paymentStatus) %>
                                </span>
                            </td>

                            <td>
                                <%= escapeHtml(fine.get("paidAt")) %>
                            </td>

                            <td>

                                <% if (!isPaid && isReturned) { %>

                                    <form method="post"
                                          action="<%= request.getContextPath() %>/admin/fines"
                                          onsubmit="return confirm('Confirm that this fine has been paid?');">

                                        <input type="hidden"
                                               name="fineId"
                                               value="<%= escapeHtml(fine.get("fineId")) %>">

                                        <button type="submit" class="pay-btn">
                                            Mark Paid
                                        </button>
                                    </form>

                                <% } else if (!isPaid) { %>

                                    <span class="disabled-note">
                                        Return book first
                                    </span>

                                <% } else { %>

                                    <span class="disabled-note">
                                        Paid
                                    </span>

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
    function searchFines() {

        const input = document.getElementById("searchInput")
            .value.toLowerCase();

        const rows = document.querySelectorAll(
            "#finesTable tbody tr"
        );

        rows.forEach(function(row) {

            row.style.display =
                row.innerText.toLowerCase().includes(input) ? "" : "none";

        });
    }
</script>

</body>
</html>
