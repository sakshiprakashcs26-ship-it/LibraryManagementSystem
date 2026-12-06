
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

    if (request.getAttribute("myFines") == null
            && request.getAttribute("loadError") == null) {

        response.sendRedirect(
                request.getContextPath() + "/student/my-fines");
        return;
    }

    List<Map<String, Object>> myFines =
            (List<Map<String, Object>>) request.getAttribute("myFines");

    Object totalUnpaid = request.getAttribute("totalUnpaid");

    String loadError = (String) request.getAttribute("loadError");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>My Fines | Libra</title>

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
            margin-bottom: 12px;
            font-size: 15px;
        }

        .amount {
            color: #c39432;
            font-size: 30px;
            font-weight: bold;
        }

        .rate {
            color: #888;
            font-size: 13px;
            margin-top: 8px;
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
            <h1>My Fines</h1>
            <p class="subtitle">
                View your overdue fines and payment records.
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

    <div class="summary-card">

        <h3>Total Unpaid Fine</h3>

        <div class="amount">
            ₹ <%= escapeHtml(totalUnpaid) %>
        </div>

        <p class="rate">
            Fine rate: ₹5 per overdue day
        </p>

    </div>

    <div class="table-container">

        <table>

            <thead>
                <tr>
                    <th>Fine ID</th>
                    <th>Book Title</th>
                    <th>Overdue Days</th>
                    <th>Fine Amount</th>
                    <th>Payment Status</th>
                    <th>Paid Date</th>
                </tr>
            </thead>

            <tbody>

                <% if (myFines == null || myFines.isEmpty()) { %>

                    <tr>
                        <td colspan="6" class="empty">
                            You have no fine records currently.
                        </td>
                    </tr>

                <% } else { %>

                    <% for (Map<String, Object> fine : myFines) {

                        String paymentStatus =
                                String.valueOf(fine.get("paymentStatus"));

                        boolean isPaid = "PAID".equals(paymentStatus);
                    %>

                        <tr>

                            <td>
                                <%= escapeHtml(fine.get("fineId")) %>
                            </td>

                            <td>
                                <strong>
                                    <%= escapeHtml(fine.get("bookTitle")) %>
                                </strong>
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
                                <span class="<%= isPaid ? "paid" : "unpaid" %>">
                                    <%= escapeHtml(paymentStatus) %>
                                </span>
                            </td>

                            <td>
                                <%= escapeHtml(fine.get("paidAt")) %>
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
