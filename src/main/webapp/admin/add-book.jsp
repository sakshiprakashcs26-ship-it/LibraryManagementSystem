
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Add New Book | Libra</title>

    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: Arial, sans-serif;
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
            max-width: 750px;
            margin: 45px auto;
            padding: 35px;
            background: white;
            border-radius: 14px;
            box-shadow: 0 8px 25px rgba(0,0,0,0.08);
        }

        h1 {
            margin-bottom: 10px;
            color: #101d3a;
        }

        .subtitle {
            color: #777;
            margin-bottom: 30px;
        }

        .form-group {
            margin-bottom: 20px;
        }

        label {
            display: block;
            margin-bottom: 8px;
            font-weight: bold;
        }

        input, textarea, select {
            width: 100%;
            padding: 13px;
            border: 1px solid #d5dbea;
            border-radius: 7px;
            font-size: 15px;
            outline: none;
        }

        input:focus, textarea:focus, select:focus {
            border-color: #d6a849;
        }

        textarea {
            resize: vertical;
            min-height: 100px;
        }

        .buttons {
            display: flex;
            gap: 15px;
            margin-top: 28px;
        }

        button, .back-btn {
            padding: 13px 24px;
            border: none;
            border-radius: 7px;
            font-size: 15px;
            cursor: pointer;
            text-decoration: none;
            text-align: center;
        }

        button {
            background: #d6a849;
            color: #101d3a;
            font-weight: bold;
        }

        button:hover {
            background: #c39432;
        }

        .back-btn {
            background: #e9edf5;
            color: #17233f;
        }

        @media(max-width: 600px) {
            .container {
                margin: 20px;
                padding: 22px;
            }

            .buttons {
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

    <h1>Add New Book</h1>
    <p class="subtitle">Enter the book details to add it to your library.</p>

    <form action="add-book" method="post">

        <div class="form-group">
            <label>Book Title</label>
            <input type="text" name="title"
                   placeholder="Enter book title" required>
        </div>

        <div class="form-group">
            <label>Author Name</label>
            <input type="text" name="author"
                   placeholder="Enter author name" required>
        </div>

        <div class="form-group">
            <label>Category</label>
            <select name="category" required>
                <option value="">Select category</option>
                <option>Programming</option>
                <option>Science</option>
                <option>Mathematics</option>
                <option>Literature</option>
                <option>History</option>
                <option>Computer Science</option>
                <option>Other</option>
            </select>
        </div>

        <div class="form-group">
            <label>ISBN</label>
            <input type="text" name="isbn"
                   placeholder="Enter ISBN number" required>
        </div>

        <div class="form-group">
            <label>Total Copies</label>
            <input type="number" name="totalCopies"
                   min="1" placeholder="Enter number of copies" required>
        </div>

        <div class="form-group">
            <label>Book Description</label>
            <textarea name="description"
                      placeholder="Write a short description"></textarea>
        </div>

        <div class="buttons">
            <button type="submit">Add Book</button>
            <a href="books.jsp" class="back-btn">Back to Books</a>
        </div>

    </form>

</div>

</body>
</html>
