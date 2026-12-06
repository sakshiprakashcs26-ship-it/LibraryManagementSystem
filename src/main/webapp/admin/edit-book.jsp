
<%@ page contentType="text/html;charset=UTF-8" language="java"
    import="java.util.Map" %>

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

    private String selected(Object current, String option) {
        return option.equals(String.valueOf(current))
                ? "selected" : "";
    }
%>

<%
    Map<String, Object> book =
            (Map<String, Object>) request.getAttribute("book");

    String errorMessage =
            (String) request.getAttribute("errorMessage");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Edit Book - Libra</title>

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
            max-width: 750px;
            margin: 40px auto;
            padding: 0 20px;
        }

        .form-card {
            background: white;
            padding: 35px;
            border-radius: 14px;
            box-shadow: 0 5px 20px rgba(0,0,0,0.05);
        }

        h1 {
            color: #14243e;
            margin-bottom: 8px;
        }

        .subtitle {
            color: #7b8492;
            margin-bottom: 25px;
        }

        .form-group {
            margin-bottom: 20px;
        }

        label {
            display: block;
            font-weight: 600;
            margin-bottom: 8px;
        }

        input, select, textarea {
            width: 100%;
            padding: 13px;
            border: 1px solid #d8dce3;
            border-radius: 7px;
            font-size: 15px;
            font-family: inherit;
        }

        input:focus, select:focus, textarea:focus {
            outline: none;
            border-color: #c69b4b;
        }

        textarea {
            min-height: 110px;
            resize: vertical;
        }

        .buttons {
            display: flex;
            gap: 12px;
            flex-wrap: wrap;
            margin-top: 25px;
        }

        .save-btn {
            background: #c69b4b;
            color: #14243e;
            border: none;
            padding: 13px 24px;
            border-radius: 7px;
            font-weight: bold;
            cursor: pointer;
        }

        .save-btn:hover {
            background: #e0b966;
        }

        .back-btn {
            background: #edf0f4;
            color: #26364e;
            padding: 13px 24px;
            border-radius: 7px;
            text-decoration: none;
            font-weight: bold;
        }

        .error {
            background: #fdeaea;
            color: #c04444;
            padding: 13px;
            border-radius: 7px;
            margin-bottom: 20px;
        }

        .info {
            color: #7b8492;
            font-size: 13px;
            margin-top: 7px;
        }

        @media(max-width: 600px) {
            .form-card {
                padding: 23px;
            }
        }
    </style>
</head>

<body>

<header>
    <div class="logo">📚 LIBRA</div>
    <a href="books.jsp">← Back to Books</a>
</header>

<main class="container">

    <div class="form-card">

        <% if (errorMessage != null) { %>
            <div class="error">
                <%= escapeHtml(errorMessage) %>
            </div>
        <% } %>

        <% if (book == null) { %>

            <h1>Book Not Available</h1>
            <p class="subtitle">
                The requested book could not be loaded.
            </p>

            <a href="books.jsp" class="back-btn">
                Back to Books
            </a>

        <% } else { %>

            <h1>Edit Book Details</h1>

            <p class="subtitle">
                Update the information for this library book.
            </p>

            <form action="<%= request.getContextPath() %>/admin/edit-book"
                  method="post">

                <input type="hidden"
                       name="bookId"
                       value="<%= escapeHtml(book.get("bookId")) %>">

                <div class="form-group">
                    <label>Book Title</label>

                    <input type="text"
                           name="title"
                           value="<%= escapeHtml(book.get("title")) %>"
                           maxlength="200"
                           required>
                </div>

                <div class="form-group">
                    <label>Author Name</label>

                    <input type="text"
                           name="author"
                           value="<%= escapeHtml(book.get("author")) %>"
                           maxlength="150"
                           required>
                </div>

                <div class="form-group">
                    <label>Category</label>

                    <select name="category" required>

                        <option value="">Select category</option>

                        <option value="Programming"
                            <%= selected(book.get("category"), "Programming") %>>
                            Programming
                        </option>

                        <option value="Science"
                            <%= selected(book.get("category"), "Science") %>>
                            Science
                        </option>

                        <option value="Mathematics"
                            <%= selected(book.get("category"), "Mathematics") %>>
                            Mathematics
                        </option>

                        <option value="Literature"
                            <%= selected(book.get("category"), "Literature") %>>
                            Literature
                        </option>

                        <option value="History"
                            <%= selected(book.get("category"), "History") %>>
                            History
                        </option>

                        <option value="Computer Science"
                            <%= selected(book.get("category"), "Computer Science") %>>
                            Computer Science
                        </option>

                        <option value="Other"
                            <%= selected(book.get("category"), "Other") %>>
                            Other
                        </option>

                    </select>
                </div>

                <div class="form-group">
                    <label>ISBN</label>

                    <input type="text"
                           name="isbn"
                           value="<%= escapeHtml(book.get("isbn")) %>"
                           maxlength="20"
                           required>
                </div>

                <div class="form-group">
                    <label>Total Copies</label>

                    <input type="number"
                           name="totalCopies"
                           value="<%= escapeHtml(book.get("totalQuantity")) %>"
                           min="1"
                           required>

                    <p class="info">
                        The number of available copies is adjusted
                        automatically when you change the total.
                    </p>
                </div>

                <div class="form-group">
                    <label>Book Description</label>

                    <textarea name="description"
                              placeholder="Write a short description"><%= escapeHtml(book.get("description")) %></textarea>
                </div>

                <div class="buttons">

                    <button type="submit" class="save-btn">
                        Save Changes
                    </button>

                    <a href="books.jsp" class="back-btn">
                        Cancel
                    </a>

                </div>

            </form>

        <% } %>

    </div>

</main>

</body>
</html>
