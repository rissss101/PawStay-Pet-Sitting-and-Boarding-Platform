<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User" %>
<%@ page import="java.util.Map" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"COORDINATOR".equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    Map<String, Double> metrics = (Map<String, Double>) request.getAttribute("metrics");
    Map<String, Integer> userRoles = (Map<String, Integer>) request.getAttribute("userRoles");
    Map<String, Integer> serviceDist = (Map<String, Integer>) request.getAttribute("serviceDist");
%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="utf-8"/>
        <meta content="width=device-width, initial-scale=1.0" name="viewport"/>
        <title>Platform Reports - PawStay Admin</title>

        <link href="https://fonts.googleapis.com/css2?family=Manrope:wght@200..800&family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet"/>
        <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&display=swap" rel="stylesheet"/>
        <link rel="stylesheet" href="<%= request.getContextPath()%>/style.css">

        <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

        <style>
            body {
                background-color: #f5f8f8;
            }
            .chart-container {
                background: white;
                padding: 1.5rem;
                border-radius: 12px;
                box-shadow: 0 2px 4px rgba(0,0,0,0.05);
                border: 1px solid var(--border-color);
            }
            .chart-header {
                margin-bottom: 1rem;
                color: var(--text-main);
                font-weight: 700;
                font-size: 1.1rem;
            }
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
                <a class="nav-item active" href="<%= request.getContextPath()%>/AdminDashboard">
                    <span class="material-symbols-outlined icon-sm">bar_chart</span> Reporting
                </a>
                <a class="nav-item" href="<%= request.getContextPath()%>/ManageUsers">
                    <span class="material-symbols-outlined icon-sm">manage_accounts</span> User Management
                </a>
                <a class="nav-item" href="<%= request.getContextPath()%>/CoordinatorVerification.jsp">
                    <span class="material-symbols-outlined icon-sm">verified</span> Service Verification
                </a>
                <a class="nav-item" href="<%= request.getContextPath()%>/ManageApplications">
                    <span class="material-symbols-outlined icon-sm">verified_user</span> Service Agreement
                </a>
                <a class="nav-item" href="<%= request.getContextPath()%>/ShadowUpdates">
                    <span class="material-symbols-outlined icon-sm">update</span> Profile Update Request
                </a>
                <a class="nav-item" href="<%= request.getContextPath()%>/ManageDisputes">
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
                    <a href="<%= request.getContextPath()%>/LogoutServlet" style="color: var(--text-muted); cursor: pointer;"><span class="material-symbols-outlined icon-sm">logout</span></a>
                </div>
            </div>
        </aside>

        <main class="admin-main">
            <header class="admin-topbar">
                <div class="flex-col">
                    <h2 style="font-size: 1.5rem; font-weight: 700; color: var(--text-main);">Platform Overview</h2>
                    <p style="font-size: 0.875rem; color: var(--text-muted);">Real-time metrics and system activity.</p>
                </div>
            </header>

            <div class="admin-content-scroll">
                <div style="max-width: 72rem; margin: 0 auto;">

                    <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(240px, 1fr)); gap: 1.5rem; margin-bottom: 2rem;">
                        <div class="card card-padding" style="background: white; border-top: 4px solid #10b981; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.05);">
                            <div style="display: flex; justify-content: space-between; align-items: center;">
                                <div>
                                    <p class="text-sm text-muted font-bold" style="text-transform: uppercase;">Total Revenue (10%)</p>
                                    <h3 style="font-size: 2rem; font-weight: 800; color: #1e293b; margin-top: 0.5rem;">RM <%= metrics != null ? String.format("%.2f", metrics.get("platformRevenue")) : "0.00"%></h3>
                                </div>
                                <div style="width: 48px; height: 48px; background: #dcfce7; color: #10b981; border-radius: 50%; display: flex; align-items: center; justify-content: center;">
                                    <span class="material-symbols-outlined" style="font-size: 28px;">account_balance</span>
                                </div>
                            </div>
                        </div>

                        <div class="card card-padding" style="background: white; border-top: 4px solid #3b82f6; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.05);">
                            <div style="display: flex; justify-content: space-between; align-items: center;">
                                <div>
                                    <p class="text-sm text-muted font-bold" style="text-transform: uppercase;">Active Bookings</p>
                                    <h3 style="font-size: 2rem; font-weight: 800; color: #1e293b; margin-top: 0.5rem;"><%= metrics != null ? metrics.get("activeBookings").intValue() : "0"%></h3>
                                </div>
                                <div style="width: 48px; height: 48px; background: #dbeafe; color: #3b82f6; border-radius: 50%; display: flex; align-items: center; justify-content: center;">
                                    <span class="material-symbols-outlined" style="font-size: 28px;">calendar_month</span>
                                </div>
                            </div>
                        </div>

                        <div class="card card-padding" style="background: white; border-top: 4px solid #8b5cf6; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.05);">
                            <div style="display: flex; justify-content: space-between; align-items: center;">
                                <div>
                                    <p class="text-sm text-muted font-bold" style="text-transform: uppercase;">Total Users</p>
                                    <h3 style="font-size: 2rem; font-weight: 800; color: #1e293b; margin-top: 0.5rem;"><%= metrics != null ? metrics.get("totalUsers").intValue() : "0"%></h3>
                                </div>
                                <div style="width: 48px; height: 48px; background: #ede9fe; color: #8b5cf6; border-radius: 50%; display: flex; align-items: center; justify-content: center;">
                                    <span class="material-symbols-outlined" style="font-size: 28px;">group</span>
                                </div>
                            </div>
                        </div>

                        <div class="card card-padding" style="background: white; border-top: 4px solid #ef4444; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.05);">
                            <div style="display: flex; justify-content: space-between; align-items: center;">
                                <div>
                                    <p class="text-sm text-muted font-bold" style="text-transform: uppercase;">Pending Disputes</p>
                                    <h3 style="font-size: 2rem; font-weight: 800; color: #1e293b; margin-top: 0.5rem;"><%= metrics != null ? metrics.get("pendingDisputes").intValue() : "0"%></h3>
                                </div>
                                <div style="width: 48px; height: 48px; background: #fee2e2; color: #ef4444; border-radius: 50%; display: flex; align-items: center; justify-content: center;">
                                    <span class="material-symbols-outlined" style="font-size: 28px;">gavel</span>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div style="display: grid; grid-template-columns: 1fr 2fr; gap: 1.5rem;">

                        <div class="chart-container">
                            <h3 class="chart-header">User Demographics</h3>
                            <div style="position: relative; height: 250px; width: 100%; display: flex; justify-content: center;">
                                <canvas id="userRoleChart"></canvas>
                            </div>
                        </div>

                        <div class="chart-container">
                            <h3 class="chart-header">Service Popularity</h3>
                            <div style="position: relative; height: 250px; width: 100%;">
                                <canvas id="serviceChart"></canvas>
                            </div>
                        </div>

                    </div>
                </div>
            </div>
        </main>

        <script>
            // 1. Setup Data for User Roles (Injected securely from Java)
            const roleLabels = [<% if (userRoles != null) {
                    for (String key : userRoles.keySet()) {%> "<%= key%>", <% }
                } %>];
                    const roleData = [<% if (userRoles != null) {
                    for (Integer val : userRoles.values()) {%> <%= val%>, <% }
                } %>];

            new Chart(document.getElementById('userRoleChart'), {
                type: 'doughnut',
                data: {
                    labels: roleLabels,
                    datasets: [{
                            data: roleData,
                            backgroundColor: ['#3b82f6', '#8b5cf6'], // Blue and Purple
                            borderWidth: 0,
                            hoverOffset: 4
                        }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: {position: 'bottom'}
                    },
                    cutout: '70%'
                }
            });

            // 2. Setup Data for Booking Services (Injected securely from Java)
            const serviceLabels = [<% if (serviceDist != null) {
                    for (String key : serviceDist.keySet()) {%> "<%= key%>", <% }
                } %>];
                    const serviceData = [<% if (serviceDist != null) {
                    for (Integer val : serviceDist.values()) {%> <%= val%>, <% }
                }%>];

            new Chart(document.getElementById('serviceChart'), {
                type: 'bar',
                data: {
                    labels: serviceLabels,
                    datasets: [{
                            label: 'Total Bookings',
                            data: serviceData,
                            backgroundColor: '#10b981', // Clean Green
                            borderRadius: 6
                        }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: {display: false} // Hide legend for single dataset bar chart
                    },
                    scales: {
                        y: {
                            beginAtZero: true,
                            ticks: {precision: 0} // Don't show decimals for booking counts
                        },
                        x: {
                            grid: {display: false}
                        }
                    }
                }
            });
        </script>
    </body>
</html>