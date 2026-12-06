
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Reset Password - Libra</title>

    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Segoe UI', sans-serif;
            background: linear-gradient(135deg, #14243e, #304b70);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
        }

        .container {
            background: white;
            width: 100%;
            max-width: 430px;
            padding: 40px;
            border-radius: 16px;
            box-shadow: 0 15px 45px rgba(0,0,0,0.25);
        }

        .logo {
            text-align: center;
            font-size: 28px;
            font-weight: bold;
            color: #14243e;
            margin-bottom: 25px;
        }

        .logo span {
            color: #c69b4b;
        }

        .icon {
            text-align: center;
            font-size: 45px;
            margin-bottom: 15px;
        }

        h2 {
            text-align: center;
            color: #17243b;
            margin-bottom: 12px;
        }

        .description {
            text-align: center;
            color: #777;
            font-size: 14px;
            margin-bottom: 28px;
        }

        label {
            display: block;
            font-weight: 600;
            color: #26364e;
            margin-bottom: 8px;
        }

        input {
            width: 100%;
            padding: 13px;
            border: 1px solid #d8dce3;
            border-radius: 7px;
            margin-bottom: 20px;
            font-size: 15px;
        }

        input:focus {
            outline: none;
            border-color: #c69b4b;
        }

        button {
            width: 100%;
            padding: 14px;
            background: #c69b4b;
            color: #14243e;
            border: none;
            border-radius: 7px;
            font-size: 16px;
            font-weight: bold;
            cursor: pointer;
            transition: 0.3s;
        }

        button:hover {
            background: #e0b966;
        }

        .back {
            display: block;
            text-align: center;
            margin-top: 23px;
            color: #a67d35;
            text-decoration: none;
            font-size: 14px;
            font-weight: 600;
        }
    </style>
</head>

<body>

<div class="container">

    <div class="logo">📚 <span>LIBRA</span></div>

    <div class="icon">🔑</div>

    <h2>Create New Password</h2>

    <p class="description">
        Choose a strong password to secure your account.
    </p>

    <form action="reset-password" method="post">

        <input type="hidden" name="token"
               value="<%= request.getParameter("token") == null ? "" : request.getParameter("token") %>">

        <label for="password">New Password</label>
        <input type="password"
               id="password"
               name="password"
               placeholder="Enter new password"
               minlength="8"
               required>

        <label for="confirmPassword">Confirm New Password</label>
        <input type="password"
               id="confirmPassword"
               name="confirmPassword"
               placeholder="Re-enter new password"
               minlength="8"
               required>

        <button type="submit">Reset Password</button>

    </form>

    <a href="login.jsp" class="back">← Back to Login</a>

</div>

</body>
</html>
