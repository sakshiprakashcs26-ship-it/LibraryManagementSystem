
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    if (session.getAttribute("userId") == null ||
        !"ADMIN".equals(session.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    java.util.Map<String, Object> profile =
        (java.util.Map<String, Object>) request.getAttribute("profile");

    if (profile == null) {
        response.sendRedirect(request.getContextPath() + "/admin/profile");
        return;
    }

    String status = request.getParameter("status");
    String message = "";

    if ("success".equals(status)) {
        message = "Your profile has been updated successfully!";
    } else if ("error".equals(status)) {
        message = "Unable to update your profile. Please try again.";
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Admin Profile | Libra</title>
<style>
* { margin:0; padding:0; box-sizing:border-box; font-family:Arial,sans-serif; }
body { background:#f4f6fb; color:#17233f; }
header { background:#101d3a; color:white; padding:22px 7%; }
header h2 { color:#e8bd63; }
.container { max-width:600px; margin:45px auto; padding:0 20px; }
.card { background:white; padding:35px; border-radius:15px;
        box-shadow:0 5px 20px rgba(0,0,0,.06); }
.icon { width:75px; height:75px; background:#101d3a; color:#e8bd63;
        border-radius:50%; display:flex; align-items:center;
        justify-content:center; font-size:32px; margin:0 auto 22px; }
h1 { text-align:center; color:#101d3a; margin-bottom:10px; }
.subtitle { text-align:center; color:#777; margin-bottom:28px; }
.form-group { margin-bottom:20px; }
label { display:block; font-weight:bold; margin-bottom:8px; }
input { width:100%; padding:13px; border:1px solid #d5dbea;
        border-radius:7px; font-size:15px; }
input:focus { outline:none; border-color:#c49a43; }
input[readonly] { background:#f0f2f7; color:#777; }
.hint { color:#888; font-size:12px; margin-top:7px; }
button { width:100%; padding:14px; background:#101d3a; color:white;
         border:none; border-radius:7px; font-size:16px;
         cursor:pointer; margin-top:10px; }
button:hover { background:#c49a43; color:#101d3a; }
.message { padding:12px; margin-bottom:20px; border-radius:7px;
           text-align:center; background:#fff3df; color:#79520b; }
.success { background:#e5f7eb; color:#176b35; }
.back { display:block; text-align:center; margin-top:22px;
        color:#101d3a; text-decoration:none; }
.back:hover { color:#c49a43; }
</style>
</head>
<body>
<header><h2>LIBRA | Admin Portal</h2></header>

<div class="container">
<div class="card">
    <div class="icon">👤</div>
    <h1>Admin Profile</h1>
    <p class="subtitle">View and update your personal information.</p>

    <% if (!message.isEmpty()) { %>
        <div class="message <%= "success".equals(status) ? "success" : "" %>">
            <%= message %>
        </div>
    <% } %>

    <form action="<%= request.getContextPath() %>/admin/profile" method="post">
        <div class="form-group">
            <label>Full Name</label>
            <input type="text" name="fullName"
                   value="<%= profile.get("fullName") %>"
                   maxlength="150" required>
        </div>

        <div class="form-group">
            <label>Email Address</label>
            <input type="email" value="<%= profile.get("email") %>" readonly>
            <p class="hint">Email changes require verification.</p>
        </div>

        <div class="form-group">
            <label>Admin ID</label>
            <input type="text" value="<%= profile.get("userId") %>" readonly>
        </div>

        <div class="form-group">
            <label>Phone Number</label>
            <input type="tel" name="phone"
                   value="<%= profile.get("phone") == null ? "" : profile.get("phone") %>"
                   pattern="[0-9]{10}" maxlength="10"
                   placeholder="Enter 10-digit phone number" required>
            <p class="hint">Enter a 10-digit phone number.</p>
        </div>

        <button type="submit">Save Changes</button>
    </form>

    <a href="<%= request.getContextPath() %>/admin/admin-dashboard.jsp"
       class="back">← Back to Dashboard</a>
</div>
</div>
</body>
</html>
