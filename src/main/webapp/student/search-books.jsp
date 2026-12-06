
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
            || !"STUDENT".equals(session.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    if (request.getAttribute("books") == null
            && request.getAttribute("loadError") == null) {
        response.sendRedirect(request.getContextPath() + "/student/library-books");
        return;
    }

    List<Map<String, Object>> books =
            (List<Map<String, Object>>) request.getAttribute("books");

    String loadError = (String) request.getAttribute("loadError");
    String keyword = request.getAttribute("keyword") == null
            ? "" : request.getAttribute("keyword").toString();

    String category = request.getAttribute("category") == null
            ? "" : request.getAttribute("category").toString();

    String result = request.getParameter("result");
    String error = request.getParameter("error");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Search Books | Libra</title>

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

        .search-card, .results {
            background: white;
            padding: 25px;
            border-radius: 12px;
            box-shadow: 0 5px 18px rgba(0,0,0,0.05);
            margin-bottom: 25px;
        }

        .search-form {
            display: flex;
            gap: 12px;
            flex-wrap: wrap;
        }

        input, select {
            padding: 14px;
            border: 1px solid #d5dbea;
            border-radius: 7px;
            font-size: 15px;
        }

        input {
            flex: 1;
            min-width: 200px;
        }

        select {
            min-width: 170px;
        }

        button {
            background: #d6a849;
            color: #101d3a;
            border: none;
            padding: 12px 20px;
            border-radius: 7px;
            font-weight: bold;
            cursor: pointer;
        }

        button:hover {
            background: #c39432;
        }

        .table-wrap {
            overflow-x: auto;
        }

        table {
            width: 100%;
            min-width: 850px;
            border-collapse: collapse;
            margin-top: 18px;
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

        .reserve-form {
            display: inline;
        }

        .reserve-btn {
            padding: 9px 14px;
        }

        .available {
            color: #21834b;
            font-weight: bold;
        }

        .unavailable {
            color: #c04444;
            font-weight: bold;
        }

        .message {
            padding: 14px;
            border-radius: 7px;
            margin-bottom: 20px;
        }

        .success {
            background: #e3f6eb;
            color: #21834b;
        }

        .error {
            background: #fdeaea;
            color: #c04444;
        }

        .empty {
            text-align: center;
            color: #888;
            padding: 35px;
        }

        @media(max-width: 600px) {
            .search-form {
                flex-direction: column;
            }

            input, select, .search-form button {
                width: 100%;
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
            <h1>Explore Our Books</h1>
            <p class="subtitle">
                Discover your next favourite book in our library.
            </p>
        </div>

        <a href="student-dashboard.jsp" class="back-btn">
            Back to Dashboard
        </a>
    </div>

    <% if ("success".equals(result)) { %>
        <div class="message success">
            Your book reservation was submitted successfully!
        </div>
    <% } %>

    <% if ("duplicate".equals(error)) { %>
        <div class="message error">
            You already have an active reservation for this book.
        </div>
    <% } else if ("book-not-found".equals(error)) { %>
        <div class="message error">
            The selected book could not be found.
        </div>
    <% } else if ("invalid".equals(error)) { %>
        <div class="message error">
            Invalid reservation request.
        </div>
    <% } else if ("inactive".equals(error)) { %>
        <div class="message error">
            Your student account is not active.
        </div>
    <% } else if ("database".equals(error)) { %>
        <div class="message error">
            Unable to save reservation. Please try again.
        </div>
    <% } %>

    <% if (loadError != null) { %>
        <div class="message error">
            <%= escapeHtml(loadError) %>
        </div>
    <% } %>

    <div class="search-card">

        <form action="<%= request.getContextPath() %>/student/library-books"
              method="get"
              class="search-form">

            <input type="text"
                   name="keyword"
                   value="<%= escapeHtml(keyword) %>"
                   placeholder="Enter book title or author...">

            <select name="category">
                <option value="">All Categories</option>
                <% String[] categories = {
                    "Programming", "Science", "Mathematics",
                    "Literature", "History", "Computer Science", "Other"
                }; %>

                <% for (String item : categories) { %>
                    <option value="<%= item %>"
                        <%= item.equals(category) ? "selected" : "" %>>
                        <%= item %>
                    </option>
                <% } %>
            </select>

            <button type="submit">Search Books</button>

        </form>

    </div>

    <div class="results">

        <h2>Search Results</h2>

        <div class="table-wrap">

            <table>

                <thead>
                    <tr>
                        <th>Book ID</th>
                        <th>Book Title</th>
                        <th>Author</th>
                        <th>Category</th>
                        <th>Total Copies</th>
                        <th>Available</th>
                        <th>Action</th>
                    </tr>
                </thead>

                <tbody>

                    <% if (books == null || books.isEmpty()) { %>

                        <tr>
                            <td colspan="7" class="empty">
                                No books found. Try another search.
                            </td>
                        </tr>

                    <% } else { %>

                        <% for (Map<String, Object> book : books) {
                            int available = ((Number)
                                    book.get("availableQuantity")).intValue();
                        %>

                            <tr>

                                <td>
                                    <%= escapeHtml(book.get("bookId")) %>
                                </td>

                                <td>
                                    <strong>
                                        <%= escapeHtml(book.get("title")) %>
                                    </strong>
                                </td>

                                <td>
                                    <%= escapeHtml(book.get("author")) %>
                                </td>

                                <td>
                                    <%= escapeHtml(book.get("category")) %>
                                </td>

                                <td>
                                    <%= escapeHtml(book.get("totalQuantity")) %>
                                </td>

                                <td class="<%= available > 0 ? "available" : "unavailable" %>">
                                    <%= available %>
                                </td>

                                <td>

                                    <form class="reserve-form"
                                          action="<%= request.getContextPath() %>/student/library-books"
                                          method="post"
                                          onsubmit="return confirm('Do you want to reserve this book?');">

                                        <input type="hidden"
                                               name="bookId"
                                               value="<%= escapeHtml(book.get("bookId")) %>">

                                        <button type="submit" class="reserve-btn">
                                            Reserve
                                        </button>

                                    </form>

                                </td>

                            </tr>

                        <% } %>

                    <% } %>

                </tbody>

            </table>

        </div>

    </div>

</div>

</body>
</html>
