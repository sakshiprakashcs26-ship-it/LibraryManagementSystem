
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List, java.util.Map" %>

<%
    if (session.getAttribute("userId") == null ||
        !"STUDENT".equals(session.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    List<Map<String, Object>> notifications =
        (List<Map<String, Object>>) request.getAttribute("notifications");

    Integer unreadCount =
        (Integer) request.getAttribute("unreadCount");

    if (unreadCount == null) unreadCount = 0;

    String message = request.getParameter("message");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Notifications | Libra</title>

    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: Arial, sans-serif;
        }

        body {
            background: #f4f6fb;
            color: #263247;
        }

        .header {
            background: #172554;
            color: white;
            padding: 25px 7%;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 15px;
        }

        .header h1 {
            font-size: 25px;
        }

        .header p {
            margin-top: 7px;
            color: #cbd5e1;
            font-size: 14px;
        }

        .container {
            max-width: 1000px;
            margin: 35px auto;
            padding: 0 20px;
        }

        .summary {
            background: white;
            padding: 23px;
            border-radius: 12px;
            box-shadow: 0 3px 15px rgba(0,0,0,.05);
            margin-bottom: 25px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 15px;
        }

        .summary h2 {
            font-size: 20px;
        }

        .count {
            color: #2563eb;
            font-weight: bold;
        }

        .notification {
            background: white;
            padding: 22px;
            border-radius: 12px;
            margin-bottom: 16px;
            box-shadow: 0 3px 12px rgba(0,0,0,.04);
            border-left: 5px solid #2563eb;
            display: flex;
            justify-content: space-between;
            gap: 20px;
            align-items: center;
        }

        .notification.read {
            border-left-color: #cbd5e1;
            opacity: .8;
        }

        .notification h3 {
            font-size: 17px;
            margin-bottom: 9px;
        }

        .notification p {
            color: #64748b;
            line-height: 1.6;
            font-size: 14px;
        }

        .meta {
            margin-top: 10px;
            font-size: 12px;
            color: #94a3b8;
        }

        .unread {
            display: inline-block;
            background: #dbeafe;
            color: #1d4ed8;
            padding: 5px 10px;
            border-radius: 20px;
            font-size: 11px;
            margin-bottom: 10px;
        }

        .read-label {
            color: #64748b;
            font-size: 12px;
            font-weight: bold;
        }

        button {
            background: #2563eb;
            color: white;
            border: none;
            padding: 10px 15px;
            border-radius: 7px;
            cursor: pointer;
            font-size: 12px;
            white-space: nowrap;
        }

        button:hover {
            background: #1d4ed8;
        }

        .mark-all {
            background: #172554;
        }

        .empty {
            text-align: center;
            background: white;
            padding: 55px 20px;
            border-radius: 12px;
            color: #64748b;
        }

        .empty .symbol {
            font-size: 45px;
            margin-bottom: 15px;
        }

        .back {
            display: inline-block;
            margin-top: 25px;
            color: #2563eb;
            text-decoration: none;
            font-weight: bold;
        }

        @media(max-width: 600px) {
            .notification {
                align-items: flex-start;
                flex-direction: column;
            }
        }
    </style>
</head>

<body>

<header class="header">
    <div>
        <h1>🔔 My Notifications</h1>
        <p>Stay updated with your library activities.</p>
    </div>
</header>

<main class="container">

    <section class="summary">
        <div>
            <h2>All Notifications</h2>
            <p style="color:#64748b;margin-top:7px;">
                You have <span class="count"><%= unreadCount %></span>
                unread notifications.
            </p>
        </div>

        <% if (notifications != null && !notifications.isEmpty()
                && unreadCount > 0) { %>
            <form method="post"
                  action="<%= request.getContextPath() %>/student/notifications">
                <input type="hidden" name="action" value="markAllRead">
                <button type="submit" class="mark-all">
                    Mark All as Read
                </button>
            </form>
        <% } %>
    </section>

    <% if (notifications == null || notifications.isEmpty()) { %>

        <section class="empty">
            <div class="symbol">🔔</div>
            <h2>No Notifications Yet</h2>
            <p style="margin-top:10px;">
                Your library updates will appear here.
            </p>
        </section>

    <% } else { %>

        <% for (Map<String, Object> n : notifications) {
            boolean isRead = Boolean.TRUE.equals(n.get("isRead"));
        %>

            <article class="notification <%= isRead ? "read" : "" %>">
                <div>
                    <% if (!isRead) { %>
                        <span class="unread">NEW</span>
                    <% } %>

                    <h3><%= n.get("title") %></h3>

                    <p><%= n.get("message") %></p>

                    <div class="meta">
                        Type: <%= n.get("type") %>
                        &nbsp; | &nbsp;
                        <%= n.get("createdAt") %>
                    </div>
                </div>

                <div>
                    <% if (!isRead) { %>
                        <form method="post"
                              action="<%= request.getContextPath() %>/student/notifications">
                            <input type="hidden" name="action" value="markRead">
                            <input type="hidden" name="notificationId"
                                   value="<%= n.get("notificationId") %>">
                            <button type="submit">Mark as Read</button>
                        </form>
                    <% } else { %>
                        <span class="read-label">✓ READ</span>
                    <% } %>
                </div>
            </article>

        <% } %>

    <% } %>

    <a class="back"
       href="<%= request.getContextPath() %>/student/student-dashboard.jsp">
        ← Back to Dashboard
    </a>

</main>

</body>
</html>
