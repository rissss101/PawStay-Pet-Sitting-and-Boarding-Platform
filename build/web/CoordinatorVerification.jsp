<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User, dao.serviceListingDAO, model.serviceListing, java.util.List" %>
<%
    model.User user = (model.User) session.getAttribute("user");
    if (user == null || !"COORDINATOR".equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    // Fetch pending listings directly for the view
    serviceListingDAO listingDAO = new serviceListingDAO();
    List<serviceListing> pendingListings = listingDAO.getPendingListings();
%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="utf-8"/>
        <meta content="width=device-width, initial-scale=1.0" name="viewport"/>
        <title>Verifications - PawStay Admin</title>
        <link href="https://fonts.googleapis.com/css2?family=Manrope:wght@200..800&family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet"/>
        <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&display=swap" rel="stylesheet"/>
        <link rel="stylesheet" href="<%= request.getContextPath()%>/style.css">
        <style> body {
                background-color: #f5f8f8;
            } </style>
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
                <a class="nav-item" href="<%= request.getContextPath()%>/CoordinatorDashboard.jsp">
                    <span class="material-symbols-outlined icon-sm">group</span> Users
                </a>
                <a class="nav-item active" href="<%= request.getContextPath()%>/CoordinatorVerification.jsp">
                    <span class="material-symbols-outlined icon-sm">verified_user</span> Service Verifications
                </a>
                <a class="nav-item" href="<%= request.getContextPath()%>/ManageApplications">
                    <span class="material-symbols-outlined icon-sm">verified_user</span> Service Agreement
                </a>
                <a class="nav-item" href="<%= request.getContextPath()%>/ShadowUpdates">
                    <span class="material-symbols-outlined icon-sm">verified_user</span> Profile Update Request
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
                    <a href="<%= request.getContextPath()%>/LogoutServlet" style="color: var(--text-muted); cursor: pointer;" title="Log Out">
                        <span class="material-symbols-outlined icon-sm">logout</span>
                    </a>
                </div>
            </div>
        </aside>

        <main class="admin-main">
            <header class="admin-topbar">
                <div class="flex-col">
                    <h2 style="font-size: 1.5rem; font-weight: 700; color: var(--text-main);">Pending Verifications</h2>
                    <p style="font-size: 0.875rem; color: var(--text-muted);">Review and approve new pet sitter service listings.</p>
                </div>
            </header>

            <div class="admin-content-scroll">
                <div style="max-width: 72rem; margin: 0 auto; display: flex; flex-direction: column; gap: 2rem;">

                    <section class="stats-grid">
                        <div class="stat-card">
                            <p class="stat-label">Pending Reviews</p>
                            <p class="stat-value" style="color: #d97706;"><%= pendingListings.size()%></p>
                        </div>
                    </section>

                    <section class="table-container">
                        <div style="overflow-x: auto;">
                            <table class="admin-table">
                                <thead>
                                    <tr>
                                        <th>Listing ID</th>
                                        <th>Sitter Details</th>
                                        <th>Service Bio</th>
                                        <th>Price / Day</th>
                                        <th class="text-right">Actions</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% if (pendingListings.isEmpty()) { %>
                                    <tr><td colspan="5" class="text-center text-muted" style="padding: 2rem;">No pending listings to review.</td></tr>
                                    <% } else {
                                        for (serviceListing listing : pendingListings) {
                                    %>
                                    <tr>
                                        <td>#<%= listing.getListingId()%></td>
                                        <td>
                                            <div class="flex-col">
                                                <span class="font-bold text-sm">Sitter ID: <%= listing.getSitterId()%></span>
                                                <span class="text-xs badge badge-warning">Pending</span>
                                            </div>
                                        </td>
                                        <td>
                                            <div class="flex-col">
                                                <span class="text-xs text-muted" style="max-width: 300px; display: block; overflow: hidden; text-overflow: ellipsis; white-space: nowrap;">
                                                    <%= listing.getBio()%>
                                                </span>
                                                <span class="font-bold text-xs mt-1"><%= listing.getServices()%></span>
                                            </div>
                                        </td>
                                        <td><span class="font-bold text-sm" style="color: var(--color-primary);">RM <%= String.format("%.2f", listing.getPricePerDay())%></span></td>
                                        <td class="text-right">
                                            <div class="flex-row gap-1" style="justify-content: flex-end;">
                                                <button onclick="openApproveModal('<%= listing.getListingId()%>')" class="btn btn-sm" style="background-color: var(--color-success); color: white; border: none; cursor: pointer;">
                                                    Approve
                                                </button>
                                                <button onclick="openRejectModal('<%= listing.getListingId()%>')" class="btn btn-sm btn-outline" style="color: var(--color-danger); border-color: var(--color-danger); cursor: pointer;">
                                                    Reject
                                                </button>
                                            </div>
                                        </td>
                                    </tr>
                                    <%  }
                                        }%>
                                </tbody>
                            </table>
                        </div>
                    </section>
                </div>
            </div>
        </main>
        <div id="approveModal" style="display: none; position: fixed; top: 0; left: 0; width: 100vw; height: 100vh; background-color: rgba(0, 0, 0, 0.4); z-index: 9999; justify-content: center; align-items: center; backdrop-filter: blur(2px);">
            <div style="background-color: var(--bg-body, #fff); padding: 2.5rem 2rem; border-radius: 16px; max-width: 400px; width: 90%; text-align: center; box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.1); animation: slideUp 0.3s ease-out;">

                <div style="width: 80px; height: 80px; border-radius: 50%; background-color: #dcfce7; color: #16a34a; display: flex; justify-content: center; align-items: center; margin: 0 auto 1.5rem auto;">
                    <span class="material-symbols-outlined" style="font-size: 40px;">verified</span>
                </div>

                <h2 style="font-weight: 800; font-size: 1.5rem; margin-bottom: 0.5rem; color: var(--text-main);">Approve Listing?</h2>
                <p style="color: var(--text-muted); font-size: 0.95rem; line-height: 1.5; margin-bottom: 2rem;">
                    Are you sure you want to approve Listing <span id="approveListingIdText" style="font-weight: bold; color: var(--text-main);"></span>? This will make the service live and visible to all pet owners.
                </p>

                <div class="flex-row gap-2">
                    <button onclick="closeModals()" style="background-color: #f1f5f9; color: #475569; flex: 1; padding: 0.85rem; border: none; border-radius: 8px; font-weight: bold; cursor: pointer;">
                        Cancel
                    </button>
                    <form action="<%= request.getContextPath()%>/coordinator" method="post" style="flex: 1; margin: 0;">
                        <input type="hidden" name="action" value="approveListing">
                        <input type="hidden" name="listingId" id="confirmApproveId" value="">
                        <button type="submit" style="background-color: var(--color-success); color: white; width: 100%; padding: 0.85rem; border: none; border-radius: 8px; font-weight: bold; cursor: pointer;">
                            Yes, Approve
                        </button>
                    </form>
                </div>
            </div>
        </div>

        <div id="rejectModal" style="display: none; position: fixed; top: 0; left: 0; width: 100vw; height: 100vh; background-color: rgba(0, 0, 0, 0.4); z-index: 9999; justify-content: center; align-items: center; backdrop-filter: blur(2px);">
            <div style="background-color: var(--bg-body, #fff); padding: 2.5rem 2rem; border-radius: 16px; max-width: 400px; width: 90%; text-align: center; box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.1); animation: slideUp 0.3s ease-out;">

                <div style="width: 80px; height: 80px; border-radius: 50%; background-color: #fee2e2; color: #dc2626; display: flex; justify-content: center; align-items: center; margin: 0 auto 1.5rem auto;">
                    <span class="material-symbols-outlined" style="font-size: 40px;">cancel</span>
                </div>

                <h2 style="font-weight: 800; font-size: 1.5rem; margin-bottom: 0.5rem; color: var(--text-main);">Reject Listing?</h2>
                <p style="color: var(--text-muted); font-size: 0.95rem; line-height: 1.5; margin-bottom: 2rem;">
                    Are you sure you want to reject Listing <span id="rejectListingIdText" style="font-weight: bold; color: var(--text-main);"></span>? The sitter will need to submit a new application.
                </p>

                <div class="flex-row gap-2">
                    <button onclick="closeModals()" style="background-color: #f1f5f9; color: #475569; flex: 1; padding: 0.85rem; border: none; border-radius: 8px; font-weight: bold; cursor: pointer;">
                        Cancel
                    </button>
                    <form action="<%= request.getContextPath()%>/coordinator" method="post" style="flex: 1; margin: 0;">
                        <input type="hidden" name="action" value="rejectListing">
                        <input type="hidden" name="listingId" id="confirmRejectId" value="">
                        <button type="submit" style="background-color: var(--color-danger); color: white; width: 100%; padding: 0.85rem; border: none; border-radius: 8px; font-weight: bold; cursor: pointer;">
                            Yes, Reject
                        </button>
                    </form>
                </div>
            </div>
        </div>
    </body>
    <script>
        function openApproveModal(listingId) {
            // Set the text in the modal so the Admin knows which one they clicked
            document.getElementById('approveListingIdText').innerText = "#" + listingId;

            // Set the hidden input value so the form sends the correct ID to Java
            document.getElementById('confirmApproveId').value = listingId;

            // Show the modal
            document.getElementById('approveModal').style.display = 'flex';
        }

        function openRejectModal(listingId) {
            document.getElementById('rejectListingIdText').innerText = "#" + listingId;
            document.getElementById('confirmRejectId').value = listingId;
            document.getElementById('rejectModal').style.display = 'flex';
        }

        function closeModals() {
            document.getElementById('approveModal').style.display = 'none';
            document.getElementById('rejectModal').style.display = 'none';
        }
    </script>
</html>