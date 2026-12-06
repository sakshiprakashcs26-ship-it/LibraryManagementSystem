<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login - Libra Library</title>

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

        .login-container {
            width: 100%;
            max-width: 430px;
            background: #fff;
            padding: 40px;
            border-radius: 16px;
            box-shadow: 0 15px 45px rgba(0,0,0,0.25);
        }

        .logo {
            text-align: center;
            font-size: 30px;
            font-weight: bold;
            color: #14243e;
            margin-bottom: 10px;
        }

        .logo span {
            color: #c69b4b;
        }

        .heading {
            text-align: center;
            margin-bottom: 28px;
        }

        .heading h2 {
            color: #17243b;
            margin-bottom: 8px;
        }

        .heading p {
            color: #777;
            font-size: 14px;
        }

        label {
            display: block;
            margin-bottom: 8px;
            font-weight: 600;
            color: #26364e;
        }

        select, input {
            width: 100%;
            padding: 13px;
            border: 1px solid #d8dce3;
            border-radius: 7px;
            margin-bottom: 20px;
            font-size: 15px;
            outline: none;
        }

        select:focus, input:focus {
            border-color: #c69b4b;
        }

        .login-btn {
            width: 100%;
            padding: 14px;
            border: none;
            border-radius: 7px;
            background: #c69b4b;
            color: #14243e;
            font-size: 16px;
            font-weight: bold;
            cursor: pointer;
            transition: 0.3s;
        }

        .login-btn:hover {
            background: #e0b966;
        }

        .links {
            text-align: center;
            margin-top: 22px;
            font-size: 14px;
        }

        .links a {
            color: #a67d35;
            text-decoration: none;
            font-weight: 600;
        }

        .links p {
            margin-top: 13px;
            color: #777;
        }

        .back {
            display: block;
            text-align: center;
            margin-top: 25px;
            color: #65748a;
            text-decoration: none;
            font-size: 14px;
        }
    </style>
</head>

<body>
<%
    if ("true".equals(request.getParameter("registered"))) {
%>
    <div style="
        background: #e5f7ed;
        color: #21864c;
        padding: 14px;
        margin: 20px auto;
        max-width: 500px;
        border-radius: 8px;
        text-align: center;">
        Registration successful! Please log in.
    </div>
<%
    }
%>
<div class="login-container">

    <div class="logo">📚 <span>LIBRA</span></div>

    <div class="heading">
        <h2>Welcome Back!</h2>
        <p>Login to access your library account.</p>
    </div>

    <form action="login" method="post">

        <label for="role">Login As</label>
        <select id="role" name="role" required>
            <option value="">Select your role</option>
            <option value="ADMIN">Admin / Librarian</option>
            <option value="STUDENT">Student</option>
        </select>

        <label for="email">Email Address</label>
        <input type="email" id="email" name="email"
               placeholder="Enter your email" required>

        <label for="password">Password</label>
        <input type="password" id="password" name="password"
               placeholder="Enter your password" required>

        <button type="submit" class="login-btn">Login</button>

    </form>

    <div class="links">
        <a href="forgot-password.jsp">Forgot Password?</a>
        <p>Don't have an account? <a href="register.jsp">Register here</a></p>
    </div>

    <a href="index.jsp" class="back">← Back to Home</a>

</div>

</body>
</html>