<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User, dao.UserDAO, java.util.List" %>
<%@ page import="dao.BookingDAO" %>
<%
    model.User user = (model.User) session.getAttribute("user");
    if (user == null || !"COORDINATOR".equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    UserDAO userDAO = new UserDAO();
    List<User> allUsers = userDAO.getAllUsers();

    // Fetch total platform revenue
    BookingDAO adminBookingDAO = new BookingDAO();
    double platformRevenue = adminBookingDAO.getTotalPlatformRevenue();
%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="utf-8"/>
        <meta content="width=device-width, initial-scale=1.0" name="viewport"/>
        <title>PawStay Coordinator Dashboard</title>

        <!-- Fonts & Icons -->
        <link href="https://fonts.googleapis.com/css2?family=Manrope:wght@200..800&family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet"/>
        <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&display=swap" rel="stylesheet"/>

        <!-- Global CSS -->
        <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">

        <style>
            body {
                background-color: #f5f8f8;
            } /* Admin specific background */
        </style>
    </head>
    <body class="admin-layout">

        <aside class="admin-sidebar">
            <div class="sidebar-header">
                <div style="width: 2.5rem; height: 2.5rem; border-radius: 0.5rem; background-color: var(--color-primary); display: flex; align-items: center; justify-content: center; color: white;">
                    <span class="material-symbols-outlined icon-md">pets</span>
                </div>
                <h1 class="sidebar-brand">PawStay Admin</h1>
            </div>

            <nav class="sidebar-nav">
                <a class="nav-item" href="<%= request.getContextPath()%>/AdminDashboard">
                    <span class="material-symbols-outlined icon-sm">bar_chart</span> Reporting
                </a>
                <a class="nav-item active" href="#">
                    <span class="material-symbols-outlined icon-sm">group</span> Users
                </a>
                <a class="nav-item" href="<%= request.getContextPath() %>/CoordinatorVerification.jsp">
                    <span class="material-symbols-outlined icon-sm">verified</span> Service Verification
                </a>

                <a class="nav-item" href="<%= request.getContextPath() %>/ManageApplications">
                    <span class="material-symbols-outlined icon-sm">verified_user</span> Service Agreement
                </a>
                <a class="nav-item" href="<%= request.getContextPath() %>/ShadowUpdates">
                    <span class="material-symbols-outlined icon-sm">verified_user</span> Profile Update Request
                </a>
                <a class="nav-item" href="<%= request.getContextPath() %>/ManageDisputes">
                    <span class="material-symbols-outlined icon-sm">gavel</span> Escrow & Disputes
                </a>
            </nav>

            <div style="padding: 1rem; border-top: 1px solid var(--border-color);">
                <div class="flex-row gap-1">
                    <div class="user-avatar-img" style="background-color: #e2e8f0; background-image: url('https://lh3.googleusercontent.com/aida-public/AB6AXuCCBaYGpjqi38j-A-kdv5ApV1gn2FtFz58NjIxYUxFd_gxuQPuDeYTaeULpFTfMkDeeJ3GX8KAVmG_LlWbral6L1LdkyAT5OXN2FbYFovhb0P4hMFN-xcrgXttgt4JuUI-VYfwzg5WBjRONYdwpHKnGZkIXZ4ENavNHFfO0w_xo4f-ZQp4A2CMbCCuyACmkq_SBV74nKbZWuJoItdvmpD_q6X1U5IDgA_EuA5ZDueEcDPLKgUrWc-efCULzgSan_rYywvUPIh6eZUU'); background-size: cover;"></div>
                    <div class="flex-col" style="margin-left: 0.5rem; flex: 1;">
                        <p style="font-size: 0.875rem; font-weight: 500; color: var(--text-main);"><%= user.getName()%></p>
                        <p style="font-size: 0.75rem; color: var(--text-muted);">Coordinator</p>
                    </div>
                    <a href="<%= request.getContextPath() %>/LogoutServlet" style="color: var(--text-muted); cursor: pointer;" title="Log Out">
                        <span class="material-symbols-outlined icon-sm">logout</span>
                    </a>
                </div>
            </div>
        </aside>

        <main class="admin-main">
            <header class="admin-topbar">
                <div class="flex-col">
                    <h2 style="font-size: 1.5rem; font-weight: 700; color: var(--text-main);">User Management</h2>
                    <p style="font-size: 0.875rem; color: var(--text-muted);">Manage and monitor all platform users.</p>
                </div>
                <div class="flex-row gap-2">
                    <button class="btn-icon">
                        <span class="material-symbols-outlined">notifications</span>
                        <span class="badge-dot"></span>
                    </button>
                </div>
            </header>


            <div class="admin-content-scroll">
                <div style="max-width: 72rem; margin: 0 auto; display: flex; flex-direction: column; gap: 2rem;">

<!--                    <div class="card card-padding flex-row align-center gap-3" style="border-left: 5px solid #10b981;">
                        <div style="background-color: #d1fae5; color: #10b981; padding: 1rem; border-radius: 12px; display: flex; justify-content: center; align-items: center;">
                            <span class="material-symbols-outlined" style="font-size: 2rem;">trending_up</span>
                        </div>
                        <div>
                            <p class="text-sm text-muted font-bold" style="text-transform: uppercase;">Total Revenue (10%)</p>
                            <p class="text-2xl font-bold mt-1" style="color: #0f172a;">RM <%= String.format("%.2f", platformRevenue)%></p>
                        </div>
                    </div>
                        
                    <section class="stats-grid">
                        <div class="stat-card">
                            <p class="stat-label">Total Users</p>
                            <p class="stat-value"><%= allUsers.size()%></p>
                        </div>
                    </section>-->

                    <section class="table-container">
                        <div style="overflow-x: auto;">
                            <table class="admin-table">
                                <thead>
                                    <tr>
                                        <th>User ID</th>
                                        <th>Name / Email</th>
                                        <th>Role</th>
                                        <th>Status</th>
                                        <th class="text-right">Action</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% for (User u : allUsers) {
                                            if ("COORDINATOR".equals(u.getRole()))
                                                continue;
                                    %>
                                    <tr>
                                        <td>#<%= u.getUserId()%></td>
                                        <td>
                                            <div class="flex-col">
                                                <span class="font-bold text-sm"><%= u.getName()%></span>
                                                <span class="text-xs text-muted"><%= u.getEmail()%></span>
                                            </div>
                                        </td>
                                        <td>
                                            <span class="badge <%= "OWNER".equals(u.getRole()) ? "badge-success" : "badge-warning"%>">
                                                <%= u.getRole()%>
                                            </span>
                                        </td>
                                        <td>
                                            <span style="color: <%= "ACTIVE".equals(u.getStatus()) ? "var(--color-success)" : "var(--color-danger)"%>; font-weight: 700; font-size: 0.75rem;">
                                                <%= u.getStatus()%>
                                            </span>
                                        </td>
                                        <td class="text-right">
                                            <form action="<%= request.getContextPath() %>/coordinator" method="post">
                                                <input type="hidden" name="action" value="toggleStatus">
                                                <input type="hidden" name="userId" value="<%= u.getUserId()%>">
                                                <input type="hidden" name="currentStatus" value="<%= u.getStatus()%>">
                                                <% if ("ACTIVE".equals(u.getStatus())) { %>
                                                <button class="btn btn-sm btn-outline" style="color: var(--color-danger); border-color: var(--color-danger);">Disable</button>
                                                <% } else { %>
                                                <button class="btn btn-sm btn-outline" style="color: var(--color-success); border-color: var(--color-success);">Enable</button>
                                                <% } %>
                                            </form>
                                        </td>
                                    </tr>
                                    <% }%>
                                </tbody>
                            </table>
                        </div>
                    </section>
                </div>
            </div>
        </main>
    </body>
</html>