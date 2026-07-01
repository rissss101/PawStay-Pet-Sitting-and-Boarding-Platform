<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User" %>
<%@ page import="model.Booking" %>
<%@ page import="java.util.List" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"COORDINATOR".equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    List<Booking> stuckBookings = (List<Booking>) request.getAttribute("stuckBookings");
%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="utf-8"/>
        <meta content="width=device-width, initial-scale=1.0" name="viewport"/>
        <title>Manage Disputes - PawStay Admin</title>

        <link href="https://fonts.googleapis.com/css2?family=Manrope:wght@200..800&family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet"/>
        <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&display=swap" rel="stylesheet"/>
        <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">

        <style>
            body { background-color: #f5f8f8; }
            .status-badge { padding: 4px 10px; border-radius: 4px; font-weight: bold; font-size: 0.75rem; letter-spacing: 0.5px; text-transform: uppercase; }
            .status-disputed { background: #fee2e2; color: #b91c1c; }
            .status-overdue { background: #fef3c7; color: #b45309; }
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
                <a class="nav-item" href="<%= request.getContextPath() %>/CoordinatorDashboard.jsp">
                    <span class="material-symbols-outlined icon-sm">group</span> Users
                </a>
                <a class="nav-item" href="<%= request.getContextPath() %>/CoordinatorVerification.jsp">
                    <span class="material-symbols-outlined icon-sm">verified</span> Service Verification
                </a>
                <a class="nav-item" href="<%= request.getContextPath() %>/ManageApplications">
                    <span class="material-symbols-outlined icon-sm">verified_user</span> Service Agreement
                </a>
                <a class="nav-item" href="<%= request.getContextPath() %>/ShadowUpdates">
                    <span class="material-symbols-outlined icon-sm">update</span> Profile Update Request
                </a>
                <a class="nav-item active" href="<%= request.getContextPath() %>/ManageDisputes">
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
                    <h2 style="font-size: 1.5rem; font-weight: 700; color: var(--text-main);">Escrow Resolution</h2>
                    <p style="font-size: 0.875rem; color: var(--text-muted);">Review and resolve stuck bookings to release held funds.</p>
                </div>
            </header>

            <div class="admin-content-scroll">
                <div style="max-width: 72rem; margin: 0 auto; display: flex; flex-direction: column; gap: 2rem;">
                    
                    <% if ("booking_completed".equals(request.getParameter("msg"))) { %>
                        <div style="background-color: #dcfce7; color: #16a34a; padding: 1rem; border-radius: 8px; border: 1px solid #bbf7d0; font-weight: bold;">
                            <span class="material-symbols-outlined" style="vertical-align: middle;">check_circle</span> Funds successfully released to the Sitter!
                        </div>
                    <% } %>

                    <div style="display: flex; flex-direction: column; gap: 1rem;">

                        <% if (stuckBookings == null || stuckBookings.isEmpty()) { %>
                        <div class="card card-padding text-center" style="padding: 4rem 2rem;">
                            <span class="material-symbols-outlined text-muted" style="font-size: 4rem;">verified</span>
                            <h3 class="font-bold text-xl mt-3">All Clear!</h3>
                            <p class="text-muted mt-1">There are no disputed or overdue bookings requiring intervention.</p>
                        </div>

                        <% } else {
                            for (Booking b : stuckBookings) {
                                String borderColor = "Disputed".equals(b.getStatus()) ? "#ef4444" : "#f59e0b";
                                String badgeClass = "Disputed".equals(b.getStatus()) ? "status-disputed" : "status-overdue";
                        %>
                        <div class="card" style="border-left: 5px solid <%= borderColor %>; box-shadow: 0 2px 4px rgba(0, 0, 0, 0.05); border-radius: 8px; overflow: hidden; background: white; transition: all 0.2s ease;">

                            <div class="card-padding" style="background-color: #ffffff; cursor: pointer; display: flex; justify-content: space-between; align-items: center; transition: background-color 0.2s;" onclick="toggleAccordion('booking-<%= b.getBookingId()%>')" onmouseover="this.style.backgroundColor = '#f8fafc'" onmouseout="this.style.backgroundColor = '#ffffff'">
                                <div style="display: flex; align-items: center; gap: 1rem;">
                                    <div style="width: 40px; height: 40px; background-color: #f1f5f9; color: #475569; border-radius: 50%; display: flex; justify-content: center; align-items: center;">
                                        <span class="material-symbols-outlined">receipt_long</span>
                                    </div>
                                    <div>
                                        <h3 class="font-bold text-lg" style="color: #1e293b; margin: 0;">Booking #<%= b.getBookingId() %></h3>
                                        <span class="text-sm text-muted">Escrow Amount: <strong style="color: var(--color-primary);">RM <%= String.format("%.2f", b.getTotalPrice()) %></strong></span>
                                    </div>
                                </div>

                                <div style="display: flex; align-items: center; gap: 0.75rem;">
                                    <span class="status-badge <%= badgeClass %>"><%= b.getStatus() %></span>
                                    
                                    <button type="button" onclick="event.stopPropagation(); openConfirmModal('<%= b.getBookingId()%>', 'pay_sitter')" style="background-color: var(--color-success); color: white; border: none; padding: 0.4rem 0.8rem; border-radius: 6px; font-weight: bold; font-size: 0.85rem; display: flex; align-items: center; gap: 4px; cursor: pointer;">
                                        <span class="material-symbols-outlined" style="font-size: 1.1rem;">payments</span> Resolve & Pay
                                    </button>

                                    <span id="icon-booking-<%= b.getBookingId()%>" class="material-symbols-outlined text-muted" style="transition: transform 0.3s ease; margin-left: 0.5rem;">expand_more</span>
                                </div>
                            </div>

                            <div id="booking-<%= b.getBookingId()%>" style="display: none; border-top: 1px solid var(--border-color); background-color: #fafafa; padding-bottom: 1rem;">
                                <div class="card-padding flex-col gap-3">
                                    
                                    <span class="text-xs font-bold text-muted block mb-2" style="text-transform: uppercase;">Transaction Details</span>
                                    
                                    <div style="display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 12px; background: #f8fafc; padding: 1.2rem; border: 1px solid #e2e8f0; border-radius: 8px;">
                                        
                                        <div style="background: white; padding: 12px; border-radius: 6px; border: 1px solid #cbd5e1;">
                                            <h4 style="color:#64748b; font-size:0.75rem; margin:0 0 10px 0; font-weight:bold;">SERVICE SCHEDULE</h4>
                                            <p style="margin:4px 0; font-size:0.9rem;"><b style="color:#475569;">Type:</b> <%= b.getServiceName() %></p>
                                            <p style="margin:4px 0; font-size:0.9rem;"><b style="color:#475569;">Start:</b> <%= b.getStartDate() %></p>
                                            <p style="margin:4px 0; font-size:0.9rem;"><b style="color:#475569;">End:</b> <%= b.getEndDate() %></p>
                                        </div>

                                        <div style="background: white; padding: 12px; border-radius: 6px; border: 1px solid #cbd5e1;">
                                            <h4 style="color:#64748b; font-size:0.75rem; margin:0 0 10px 0; font-weight:bold;">PET OWNER (BUYER)</h4>
                                            <p style="margin:4px 0; font-size:0.9rem;"><b style="color:#475569;">Name:</b> <%= b.getOwnerName() != null ? b.getOwnerName() : "User #" + b.getOwnerId() %></p>
                                            <p style="margin:4px 0; font-size:0.9rem;"><b style="color:#475569;">Role:</b> Paid the Escrow</p>
                                        </div>

                                        <div style="background: white; padding: 12px; border-radius: 6px; border: 1px solid #cbd5e1;">
                                            <h4 style="color:#64748b; font-size:0.75rem; margin:0 0 10px 0; font-weight:bold;">PET SITTER (PROVIDER)</h4>
                                            <p style="margin:4px 0; font-size:0.9rem;"><b style="color:#475569;">Name:</b> <%= b.getSitterName() != null ? b.getSitterName() : "Sitter Profile Found" %></p>
                                            <p style="margin:4px 0; font-size:0.9rem;"><b style="color:#475569;">Role:</b> Awaiting Payout (90%)</p>
                                        </div>

                                    </div>
                                </div>
                            </div>
                        </div>
                        <%      }
                            }
                        %>
                    </div>
                </div>
            </div>
        </main>

        <div id="adminConfirmModal" style="display: none; position: fixed; top: 0; left: 0; width: 100vw; height: 100vh; background-color: rgba(0, 0, 0, 0.5); z-index: 9999; justify-content: center; align-items: center; backdrop-filter: blur(2px);">
            <div style="background-color: var(--bg-body, #fff); padding: 2rem; border-radius: 12px; max-width: 420px; width: 90%; text-align: center; box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.1);">

                <div id="modalIconContainer" style="width: 60px; height: 60px; border-radius: 50%; display: flex; justify-content: center; align-items: center; margin: 0 auto 1rem auto; transition: all 0.3s;">
                    <span id="modalIcon" class="material-symbols-outlined" style="font-size: 32px;"></span>
                </div>

                <h2 id="modalTitle" style="font-weight: 800; font-size: 1.25rem; margin-bottom: 0.5rem; color: var(--text-main);">Confirm Resolution</h2>
                <p id="modalDesc" style="color: var(--text-muted); font-size: 0.95rem; line-height: 1.5; margin-bottom: 1.5rem;"></p>

                <form action="<%= request.getContextPath() %>/CompleteBooking" method="POST" id="adminActionForm" style="display: flex; gap: 1rem; margin: 0;">
                    <input type="hidden" name="bookingId" id="modalBookingId">
                    <input type="hidden" name="action" id="modalAction">

                    <button type="button" onclick="closeConfirmModal()" style="flex: 1; background: #f1f5f9; color: #475569; padding: 0.75rem; border: none; border-radius: 8px; font-weight: bold; cursor: pointer;">Cancel</button>
                    <button type="submit" id="modalSubmitBtn" style="flex: 1; color: white; padding: 0.75rem; border: none; border-radius: 8px; font-weight: bold; cursor: pointer;">Confirm</button>
                </form>
            </div>
        </div>

        <script>
            function toggleAccordion(id) {
                const detailsDiv = document.getElementById(id);
                const iconSpan = document.getElementById('icon-' + id);

                if (detailsDiv.style.display === 'none' || detailsDiv.style.display === '') {
                    detailsDiv.style.display = 'block';
                    iconSpan.style.transform = 'rotate(180deg)';
                } else {
                    detailsDiv.style.display = 'none';
                    iconSpan.style.transform = 'rotate(0deg)';
                }
            }

            function openConfirmModal(bookingId, actionType) {
                document.getElementById('modalBookingId').value = bookingId;
                document.getElementById('modalAction').value = actionType;

                const iconContainer = document.getElementById('modalIconContainer');
                const icon = document.getElementById('modalIcon');
                const title = document.getElementById('modalTitle');
                const desc = document.getElementById('modalDesc');
                const submitBtn = document.getElementById('modalSubmitBtn');

                if (actionType === 'pay_sitter') {
                    iconContainer.style.backgroundColor = '#dcfce7';
                    iconContainer.style.color = '#16a34a';
                    icon.textContent = 'payments';

                    title.textContent = 'Release Escrow Funds?';
                    desc.innerHTML = 'This will mark Booking <b>#' + bookingId + '</b> as Completed and instantly transfer the 90% payout to the Sitter\'s digital wallet. This action cannot be undone.';

                    submitBtn.style.backgroundColor = 'var(--color-success)';
                    submitBtn.textContent = 'Yes, Release Funds';
                } 

                document.getElementById('adminConfirmModal').style.display = 'flex';
            }

            function closeConfirmModal() {
                document.getElementById('adminConfirmModal').style.display = 'none';
            }
        </script>
    </body>
</html>