
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Students | Libra</title>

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
            max-width: 1150px;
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

        .search-box {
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
            background: white;
            padding: 20px;
            border-radius: 12px;
            overflow-x: auto;
            box-shadow: 0 5px 18px rgba(0,0,0,0.05);
        }

        table {
            width: 100%;
            border-collapse: collapse;
            min-width: 700px;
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
            background: #e5f7ed;
            color: #21864c;
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 13px;
        }

        .empty {
            text-align: center;
            color: #888;
            padding: 35px;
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
            <h1>Manage Students</h1>
            <p class="subtitle">View and manage registered library students.</p>
        </div>

        <a href="admin-dashboard.jsp" class="back-btn">
            Back to Dashboard
        </a>
    </div>

    <div class="search-box">
        <input type="text" id="searchInput"
               placeholder="Search by name, email or Student ID..."
               onkeyup="searchStudents()">
    </div>

    <div class="table-container">

        <table id="studentsTable">
            <thead>
                <tr>
                    <th>Student ID</th>
                    <th>Full Name</th>
                    <th>Email</th>
                    <th>Phone</th>
                    <th>Status</th>
                    <th>Actions</th>
                </tr>
            </thead>

            <tbody>
                <tr>
                    <td colspan="6" class="empty">
                        No students to display yet.
                        Registered students will appear here.
                    </td>
                </tr>
            </tbody>
        </table>

    </div>

</div>

<script>
    function searchStudents() {
        let input = document.getElementById("searchInput")
            .value.toLowerCase();

        let rows = document.querySelectorAll(
            "#studentsTable tbody tr"
        );

        rows.forEach(function(row) {
            row.style.display =
                row.innerText.toLowerCase().includes(input)
                ? ""
                : "none";
        });
    }
</script>

</body>
</html>
