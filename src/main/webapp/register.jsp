<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Student Registration - Libra</title>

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
            padding: 25px;
        }

        .register-container {
            background: white;
            width: 100%;
            max-width: 520px;
            padding: 35px 40px;
            border-radius: 16px;
            box-shadow: 0 15px 45px rgba(0,0,0,0.25);
        }

        .logo {
            text-align: center;
            font-size: 28px;
            font-weight: bold;
            color: #14243e;
            margin-bottom: 10px;
        }

        .logo span {
            color: #c69b4b;
        }

        h2 {
            text-align: center;
            color: #17243b;
            margin-bottom: 8px;
        }

        .subtitle {
            text-align: center;
            color: #777;
            font-size: 14px;
            margin-bottom: 25px;
        }

        label {
            display: block;
            color: #26364e;
            font-weight: 600;
            margin-bottom: 7px;
        }

        input {
            width: 100%;
            padding: 12px;
            border: 1px solid #d8dce3;
            border-radius: 7px;
            margin-bottom: 17px;
            font-size: 14px;
            outline: none;
        }

        input:focus {
            border-color: #c69b4b;
        }

        .register-btn {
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

        .register-btn:hover {
            background: #e0b966;
        }

        .bottom-link {
            text-align: center;
            margin-top: 20px;
            color: #777;
            font-size: 14px;
        }

        a {
            color: #a67d35;
            text-decoration: none;
            font-weight: 600;
        }

        .back {
            display: block;
            text-align: center;
            margin-top: 20px;
            color: #65748a;
            font-size: 14px;
        }
    </style>
</head>

<body>
<%
    String errorMessage =
        (String) request.getAttribute("errorMessage");

    if (errorMessage != null) {
%>
    <div style="
        background: #ffe6e6;
        color: #b42318;
        padding: 14px;
        margin: 20px auto;
        max-width: 500px;
        border-radius: 8px;
        text-align: center;">
        <%= errorMessage %>
    </div>
<%
    }
%>
<div class="register-container">

    <div class="logo">📚 <span>LIBRA</span></div>

    <h2>Create Your Account</h2>
    <p class="subtitle">Join our library community today.</p>

    <form action="register" method="post">

        <label for="fullName">Full Name</label>
        <input type="text" id="fullName" name="fullName"
               placeholder="Enter your full name" required>

        <label for="email">Email Address</label>
        <input type="email" id="email" name="email"
               placeholder="Enter your email" required>

        <label for="studentId">Student ID</label>
        <input type="text" id="studentId" name="studentId"
               placeholder="Enter your student ID" required>

        <label for="phone">Phone Number</label>
        <input type="tel" id="phone" name="phone"
               placeholder="Enter your phone number"
               pattern="[0-9]{10}" maxlength="10" required>

        <label for="password">Password</label>
        <input type="password" id="password" name="password"
               placeholder="Create a password" minlength="8" required>

        <label for="confirmPassword">Confirm Password</label>
        <input type="password" id="confirmPassword"
               name="confirmPassword"
               placeholder="Re-enter your password"
               minlength="8" required>

        <button type="submit" class="register-btn">
            Create Account
        </button>

    </form>

    <p class="bottom-link">
        Already have an account? <a href="login.jsp">Login here</a>
    </p>

    <a href="index.jsp" class="back">← Back to Home</a>

</div>

</body>
</html>