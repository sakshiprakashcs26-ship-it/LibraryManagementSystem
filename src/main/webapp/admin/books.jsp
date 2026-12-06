
<%@ page contentType="text/html;charset=UTF-8" language="java"
    import="com.library.management.dao.BookDAO,java.util.List,java.util.Map,java.util.Collections" %>

<%!
    private String escapeHtml(Object value) {
        if (value == null) {
            return "";
        }

        return value.toString()
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
%>

<%
    // Protect the Admin Books page
    if (request.getSession(false) == null
            || request.getSession(false).getAttribute("userId") == null
            || !"ADMIN".equals(
                request.getSession(false).getAttribute("role"))) {

        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    // Retrieve all books from MySQL
    List<Map<String, Object>> books;
    String booksError = null;

    try {
        books = new BookDAO().getAllBooks();
    } catch (Exception e) {
        application.log("Unable to load books", e);
        books = Collections.emptyList();
        booksError = "Unable to load books. Please check the server logs.";
    }

    boolean bookAdded = "true".equals(request.getParameter("added"));
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Manage Books - Libra</title>

    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Segoe UI', sans-serif;
            background: #f4f6fa;
            color: #26364e;
        }

        header {
            background: #14243e;
            color: white;
            padding: 20px 5%;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .logo {
            font-size: 25px;
            font-weight: bold;
            color: #e5bd70;
        }

        header a {
            color: white;
            text-decoration: none;
        }

        .container {
            padding: 35px 5%;
        }

        .page-heading {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 15px;
            margin-bottom: 28px;
        }

        .page-heading h1 {
            color: #14243e;
            margin-bottom: 7px;
        }

        .page-heading p {
            color: #7b8492;
        }

        .btn {
            background: #c69b4b;
            color: #14243e;
            border: none;
            padding: 12px 20px;
            border-radius: 7px;
            font-weight: bold;
            cursor: pointer;
            text-decoration: none;
        }

        .btn:hover {
            background: #e0b966;
        }

        .search-box {
            background: white;
            padding: 20px;
            border-radius: 12px;
            margin-bottom: 25px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.04);
        }

        .search-box input {
            width: 100%;
            padding: 13px;
            border: 1px solid #d8dce3;
            border-radius: 7px;
            font-size: 15px;
            outline: none;
        }

        .search-box input:focus {
            border-color: #c69b4b;
        }

        .table-container {
            background: white;
            border-radius: 12px;
            padding: 22px;
            overflow-x: auto;
            box-shadow: 0 4px 15px rgba(0,0,0,0.04);
        }

        .table-container h2 {
            margin-bottom: 20px;
            color: #14243e;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            min-width: 850px;
        }

        th, td {
            text-align: left;
            padding: 15px 12px;
            border-bottom: 1px solid #edf0f4;
            font-size: 14px;
        }

        th {
            background: #f4f6fa;
            color: #53627a;
        }

        tbody tr:hover {
            background: #fafbfd;
        }

        .status {
            background: #e5f5eb;
            color: #247a45;
            padding: 6px 10px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: bold;
            white-space: nowrap;
        }

        .notice {
            padding: 14px 18px;
            border-radius: 8px;
            margin-bottom: 22px;
        }

        .success {
            background: #e5f5eb;
            color: #247a45;
        }

        .error {
            background: #fdeaea;
            color: #c04444;
        }

        .back {
            display: inline-block;
            margin-top: 25px;
            color: #a67d35;
            text-decoration: none;
            font-weight: 600;
        }

        @media(max-width: 600px) {
            .container {
                padding: 25px 4%;
            }
        }
    </style>
</head>

<body>

<header>
    <div class="logo">📚 LIBRA</div>
    <a href="admin-dashboard.jsp">← Dashboard</a>
</header>

<main class="container">

    <div class="page-heading">
        <div>
            <h1>Manage Books</h1>
            <p>Add, update, search and manage your library collection.</p>
        </div>

        <a href="add-book.jsp" class="btn">＋ Add New Book</a>
    </div>

    <% if (bookAdded) { %>
        <div class="notice success">
            ✓ Book added successfully!
        </div>
    <% } %>

    <% if (booksError != null) { %>
        <div class="notice error">
            <%= escapeHtml(booksError) %>
        </div>
    <% } %>

    <section class="search-box">
        <input type="search"
               id="bookSearch"
               placeholder="🔍 Search by book title, author, category or ISBN...">
    </section>

    <section class="table-container">

        <h2>Book Collection</h2>

        <table id="booksTable">

            <thead>
                <tr>
                    <th>Book ID</th>
                    <th>Book Title</th>
                    <th>Author</th>
                    <th>Category</th>
                    <th>ISBN</th>
                    <th>Total Copies</th>
                    <th>Available</th>
                    <th>Actions</th>
                </tr>
            </thead>

            <tbody>

                <% if (booksError != null) { %>

                    <tr>
                        <td colspan="8"
                            style="text-align:center; padding:30px; color:#c04444;">
                            Books could not be loaded.
                        </td>
                    </tr>

                <% } else if (books == null || books.isEmpty()) { %>

                    <tr>
                        <td colspan="8"
                            style="text-align:center; padding:30px; color:#7b8492;">
                            No books to display yet. Add your first book!
                        </td>
                    </tr>

                <% } else { %>

                    <% for (Map<String, Object> book : books) { %>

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
                                <%= escapeHtml(book.get("isbn")) %>
                            </td>

                            <td>
                                <%= escapeHtml(book.get("totalQuantity")) %>
                            </td>

                            <td>
                                <span class="status">
                                    <%= escapeHtml(book.get("availableQuantity")) %>
                                    Available
                                </span>
                            </td>

                            
                                <td>
    
    <a href="<%= request.getContextPath() %>/admin/edit-book?id=<%= book.get("bookId") %>"
       style="color:#3566a5; text-decoration:none; font-weight:600; margin-right:12px;">
        Edit
    </a>

    <form action="<%= request.getContextPath() %>/admin/delete-book"
          method="post"
          style="display:inline;"
          onsubmit="return confirm('Are you sure you want to delete this book?');">

        <input type="hidden"
               name="bookId"
               value="<%= book.get("bookId") %>">

        <button type="submit"
                style="background:none; border:none; color:#c04444; font-weight:600; cursor:pointer;">
            Delete
        </button>
    </form>

</td>
                            
                        </tr>

                    <% } %>

                <% } %>

            </tbody>

        </table>

    </section>

    <a href="admin-dashboard.jsp" class="back">
        ← Back to Dashboard
    </a>

</main>

<script>
    const searchInput = document.getElementById("bookSearch");

    searchInput.addEventListener("input", function () {

        const filter = this.value.toLowerCase();

        const rows = document.querySelectorAll(
            "#booksTable tbody tr"
        );

        rows.forEach(function (row) {

            row.style.display =
                row.innerText.toLowerCase().includes(filter)
                    ? ""
                    : "none";

        });
    });
</script>

</body>
</html>
