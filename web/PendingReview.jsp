<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"SITTER".equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html class="light" lang="en">
    <head>
        <meta charset="utf-8"/>
        <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
        <title>Application Under Review - PawStay</title>
        <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;700;800&display=swap" rel="stylesheet"/>
        <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&display=swap" rel="stylesheet"/>
        <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
    </head>
    <body style="background-color: #f8fafc; display: flex; flex-direction: column; min-height: 100vh;">

        <jsp:include page="navbar.jsp" />

        <main style="flex: 1; display: flex; flex-direction: column; justify-content: center; align-items: center; padding: 2rem;">

            <div class="card text-center" style="max-width: 500px; width: 100%; padding: 3rem; border-top: 6px solid #f59e0b; box-shadow: 0 10px 25px -5px rgba(0, 0, 0, 0.1); border-radius: 12px; background: white; border-left: 1px solid var(--border-color); border-right: 1px solid var(--border-color); border-bottom: 1px solid var(--border-color);">

                <span class="material-symbols-outlined mb-3" style="font-size: 4rem; color: #f59e0b;">
                    hourglass_empty
                </span>

                <h2 class="font-bold text-2xl mb-3" style="color: #1e293b;">Application Under Review</h2>

                <p style="color: #475569; line-height: 1.6; font-size: 1.05rem; margin-bottom: 2rem;">
                    Your Sitter profile is currently being reviewed by a Coordinator. You will be able to create service listings and accept bookings once your background check is approved.
                </p>

                <a href="<%= request.getContextPath() %>/SitterDashboard.jsp" class="btn font-bold block" style="background-color: var(--color-primary); color: white; padding: 1rem 1.5rem; border-radius: 8px; text-decoration: none;">
                    Return to Dashboard
                </a>

            </div>
        </main>

        <jsp:include page="footer.jsp" />

    </body>
</html>