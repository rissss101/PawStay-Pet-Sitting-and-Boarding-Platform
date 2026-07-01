<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User" %>
<%@ page import="model.SitterUpdateRequest" %>
<%@ page import="java.util.List" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"COORDINATOR".equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    List<SitterUpdateRequest> pendingUpdates = (List<SitterUpdateRequest>) request.getAttribute("pendingUpdates");
%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="utf-8"/>
        <meta content="width=device-width, initial-scale=1.0" name="viewport"/>
        <title>Manage Updates - PawStay Admin</title>

        <link href="https://fonts.googleapis.com/css2?family=Manrope:wght@200..800&family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet"/>
        <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&display=swap" rel="stylesheet"/>

        <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">

        <style>
            body {
                background-color: #f5f8f8;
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
                <a class="nav-item active" href="<%= request.getContextPath() %>/ShadowUpdates">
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
                    <h2 style="font-size: 1.5rem; font-weight: 700; color: var(--text-main);">Pending Profile Updates</h2>
                    <p style="font-size: 0.875rem; color: var(--text-muted);">Review and approve requested capacity and address changes.</p>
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

                    <div style="display: flex; flex-direction: column; gap: 1rem;">

                        <% if (pendingUpdates == null || pendingUpdates.isEmpty()) { %>
                        <div class="card card-padding text-center" style="padding: 4rem 2rem;">
                            <span class="material-symbols-outlined text-muted" style="font-size: 4rem;">task_alt</span>
                            <h3 class="font-bold text-xl mt-3">All Caught Up!</h3>
                            <p class="text-muted mt-1">There are no pending profile updates to review.</p>
                        </div>

                        <% } else {
                            for (SitterUpdateRequest update : pendingUpdates) {
                        %>
                        <div class="card" style="border-left: 5px solid #3b82f6; box-shadow: 0 2px 4px rgba(0, 0, 0, 0.05); border-radius: 8px; overflow: hidden; background: white; transition: all 0.2s ease;">

                            <div class="card-padding" style="background-color: #ffffff; cursor: pointer; display: flex; justify-content: space-between; align-items: center; transition: background-color 0.2s;" onclick="toggleAccordion('update-<%= update.getRequestId()%>')" onmouseover="this.style.backgroundColor = '#f8fafc'" onmouseout="this.style.backgroundColor = '#ffffff'">
                                <div style="display: flex; align-items: center; gap: 1rem;">
                                    <div style="width: 40px; height: 40px; background-color: #dbeafe; color: #2563eb; border-radius: 50%; display: flex; justify-content: center; align-items: center;">
                                        <span class="material-symbols-outlined">manage_accounts</span>
                                    </div>
                                    <div>
                                        <h3 class="font-bold text-lg" style="color: #1e293b; margin: 0;"><%= update.getSitterName()%></h3>
                                        <span class="text-sm text-muted">Requested: <%= update.getRequestedAt().toString().substring(0, 10)%></span>
                                    </div>
                                </div>

                                <div style="display: flex; align-items: center; gap: 0.75rem;">
                                    <button type="button" onclick="event.stopPropagation(); openConfirmModal('approve', '<%= update.getRequestId()%>', '<%= update.getSitterId()%>', '<%= update.getSitterName().replace("'", "\\'")%>')" style="background-color: var(--color-success); color: white; border: none; padding: 0.4rem 0.8rem; border-radius: 6px; font-weight: bold; font-size: 0.85rem; display: flex; align-items: center; gap: 4px; cursor: pointer; transition: opacity 0.2s;" onmouseover="this.style.opacity = '0.8'" onmouseout="this.style.opacity = '1'">
                                        <span class="material-symbols-outlined" style="font-size: 1.1rem;">check_circle</span> Approve
                                    </button>

                                    <button type="button" onclick="event.stopPropagation(); openConfirmModal('reject', '<%= update.getRequestId()%>', '<%= update.getSitterId()%>', '<%= update.getSitterName().replace("'", "\\'")%>')" style="background-color: white; border: 1px solid #ef4444; color: #ef4444; padding: 0.4rem 0.8rem; border-radius: 6px; font-weight: bold; font-size: 0.85rem; display: flex; align-items: center; gap: 4px; cursor: pointer; transition: background-color 0.2s;" onmouseover="this.style.backgroundColor = '#fef2f2'" onmouseout="this.style.backgroundColor = 'white'">
                                        <span class="material-symbols-outlined" style="font-size: 1.1rem;">cancel</span> Reject
                                    </button>

                                    <span id="icon-update-<%= update.getRequestId()%>" class="material-symbols-outlined text-muted" style="transition: transform 0.3s ease; margin-left: 0.5rem;">expand_more</span>
                                </div>
                            </div>

                            <div id="update-<%= update.getRequestId()%>" style="display: none; border-top: 1px solid var(--border-color); background-color: #fafafa; padding-bottom: 1rem;">
                                <div class="card-padding flex-col gap-3">

                                    <div>
                                        <span class="text-xs font-bold text-muted block mb-2" style="text-transform: uppercase;">Requested Changes</span>
                                        <div class="raw-json-data" style="display: none;"><%= update.getRequestedChanges()%></div>
                                        <div class="formatted-ui-card" style="display: grid; grid-template-columns: 1fr 1fr; gap: 12px; background: #f8fafc; padding: 1.2rem; border: 1px solid #e2e8f0; border-radius: 8px;"></div>
                                    </div>

                                    <div style="margin-top: 1rem;">
                                        <span class="text-xs font-bold text-muted block mb-2" style="text-transform: uppercase;">New Environment Proofs</span>
                                        <div style="display: flex; gap: 12px; overflow-x: auto; padding-bottom: 8px; scrollbar-width: thin;">
                                            <%
                                                String proofs = update.getSupportingProofs();
                                                if (proofs != null && !proofs.trim().isEmpty()) {
                                                    String[] imgArray = proofs.split(",");
                                                    for (String img : imgArray) {
                                                        String imageLink = request.getContextPath() + "/images/Proofs/" + img.trim();
                                            %>
                                            <a href="<%= imageLink%>" target="_blank" title="Click to view full image">
                                                <div style="min-width: 140px; height: 140px; border-radius: 8px; border: 2px solid var(--border-color); background-image: url('<%= imageLink%>'); background-size: cover; background-position: center; box-shadow: 0 2px 4px rgba(0,0,0,0.05); transition: transform 0.2s; cursor: pointer;" onmouseover="this.style.transform = 'scale(1.05)'" onmouseout="this.style.transform = 'scale(1)'"></div>
                                            </a>
                                            <%
                                                }
                                            } else {
                                            %>
                                            <div style="background: #fef2f2; border: 1px dashed #fca5a5; padding: 1rem; border-radius: 8px; width: 100%;">
                                                <p class="text-sm font-bold" style="color: #dc2626; margin:0;">No new proof images provided.</p>
                                            </div>
                                            <% }%>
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

                <h2 id="modalTitle" style="font-weight: 800; font-size: 1.25rem; margin-bottom: 0.5rem; color: var(--text-main);">Confirm Action</h2>
                <p id="modalDesc" style="color: var(--text-muted); font-size: 0.95rem; line-height: 1.5; margin-bottom: 1.5rem;"></p>

                <form action="<%= request.getContextPath() %>/ShadowUpdates" method="POST" id="adminActionForm" style="display: flex; gap: 1rem; margin: 0;">
                    <input type="hidden" name="requestId" id="modalRequestId">
                    <input type="hidden" name="sitterId" id="modalSitterId">
                    <input type="hidden" name="action" id="modalAction">

                    <button type="button" onclick="closeConfirmModal()" style="flex: 1; background: #f1f5f9; color: #475569; padding: 0.75rem; border: none; border-radius: 8px; font-weight: bold; cursor: pointer;">Cancel</button>
                    <button type="submit" id="modalSubmitBtn" style="flex: 1; color: white; padding: 0.75rem; border: none; border-radius: 8px; font-weight: bold; cursor: pointer; transition: opacity 0.2s;" onmouseover="this.style.opacity = '0.9'" onmouseout="this.style.opacity = '1'">Confirm</button>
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

            function openConfirmModal(actionType, requestId, sitterId, sitterName) {
                document.getElementById('modalRequestId').value = requestId;
                document.getElementById('modalSitterId').value = sitterId;
                document.getElementById('modalAction').value = actionType;

                const iconContainer = document.getElementById('modalIconContainer');
                const icon = document.getElementById('modalIcon');
                const title = document.getElementById('modalTitle');
                const desc = document.getElementById('modalDesc');
                const submitBtn = document.getElementById('modalSubmitBtn');

                if (actionType === 'approve') {
                    iconContainer.style.backgroundColor = '#dcfce7';
                    iconContainer.style.color = '#16a34a';
                    icon.textContent = 'check_circle';

                    title.textContent = 'Approve Profile Update?';
                    desc.innerHTML = 'Are you sure you want to approve <b>' + sitterName + '</b>\'s profile update? This will overwrite their live limits/address.';

                    submitBtn.style.backgroundColor = 'var(--color-success)';
                    submitBtn.textContent = 'Yes, Approve';
                } else {
                    iconContainer.style.backgroundColor = '#fef2f2';
                    iconContainer.style.color = '#dc2626';
                    icon.textContent = 'cancel';

                    title.textContent = 'Reject Profile Update?';
                    desc.innerHTML = 'Are you sure you want to reject this update request from <b>' + sitterName + '</b>? Their live profile will remain unchanged.';

                    submitBtn.style.backgroundColor = '#dc2626';
                    submitBtn.textContent = 'Yes, Reject';
                }

                document.getElementById('adminConfirmModal').style.display = 'flex';
            }

            function closeConfirmModal() {
                document.getElementById('adminConfirmModal').style.display = 'none';
            }

            // DYNAMIC JSON TO UI BUILDER (Old vs New Layout)
            document.addEventListener("DOMContentLoaded", function () {
                const rawDataElements = document.querySelectorAll('.raw-json-data');
                const uiContainers = document.querySelectorAll('.formatted-ui-card');

                rawDataElements.forEach((rawEl, index) => {
                    try {
                        const obj = JSON.parse(rawEl.textContent.trim());
                        const container = uiContainers[index];
                        let html = '';

                        if (obj.type === 'ADDRESS') {
                            html += '<div style="grid-column: 1 / -1; margin-bottom: 8px;">' +
                                    '<span style="background: #dbeafe; color: #1e40af; padding: 4px 10px; border-radius: 4px; font-weight: bold; font-size: 0.75rem; letter-spacing: 0.5px;">LOCATION UPDATE</span>' +
                                    '</div>';

                            html += '<div style="display: grid; grid-template-columns: 1fr 1fr; gap: 1rem; grid-column: 1 / -1;">' +
                                    // OLD DATA COLUMN
                                    '<div style="background: #f1f5f9; padding: 12px; border-radius: 6px; border: 1px solid #cbd5e1;">' +
                                    '<h4 style="color:#64748b; font-size:0.75rem; margin:0 0 10px 0; font-weight:bold;">CURRENT ADDRESS</h4>' +
                                    '<p style="margin:4px 0; font-size:0.9rem;"><b style="color:#475569;">Unit:</b> ' + (obj.old_unitNo || 'N/A') + '</p>' +
                                    '<p style="margin:4px 0; font-size:0.9rem;"><b style="color:#475569;">Street:</b> ' + obj.old_street + '</p>' +
                                    '<p style="margin:4px 0; font-size:0.9rem;"><b style="color:#475569;">City:</b> ' + obj.old_city + '</p>' +
                                    '<p style="margin:4px 0; font-size:0.9rem;"><b style="color:#475569;">State:</b> ' + obj.old_state + '</p>' +
                                    '<p style="margin:4px 0; font-size:0.9rem;"><b style="color:#475569;">Zip:</b> ' + obj.old_zipCode + '</p>' +
                                    '</div>' +
                                    // NEW DATA COLUMN
                                    '<div style="background: #eff6ff; padding: 12px; border-radius: 6px; border: 1px solid #bfdbfe;">' +
                                    '<h4 style="color:#2563eb; font-size:0.75rem; margin:0 0 10px 0; font-weight:bold;">REQUESTED ADDRESS</h4>' +
                                    '<p style="margin:4px 0; font-size:0.9rem;"><b style="color:#1e3a8a;">Unit:</b> ' + (obj.new_unitNo || 'N/A') + '</p>' +
                                    '<p style="margin:4px 0; font-size:0.9rem;"><b style="color:#1e3a8a;">Street:</b> ' + obj.new_street + '</p>' +
                                    '<p style="margin:4px 0; font-size:0.9rem;"><b style="color:#1e3a8a;">City:</b> ' + obj.new_city + '</p>' +
                                    '<p style="margin:4px 0; font-size:0.9rem;"><b style="color:#1e3a8a;">State:</b> ' + obj.new_state + '</p>' +
                                    '<p style="margin:4px 0; font-size:0.9rem;"><b style="color:#1e3a8a;">Zip:</b> ' + obj.new_zipCode + '</p>' +
                                    '</div>' +
                                    '</div>';

                        } else if (obj.type === 'CAPACITY') {
                            html += '<div style="grid-column: 1 / -1; margin-bottom: 8px;">' +
                                        '<span style="background: #fce7f3; color: #9d174d; padding: 4px 10px; border-radius: 4px; font-weight: bold; font-size: 0.75rem; letter-spacing: 0.5px;">CAPACITY UPDATE</span>' +
                                     '</div>';
                            
                            // BULLETPROOFING: Handles both new format and old test data format
                            const oldHome = obj.old_home !== undefined ? obj.old_home : 'N/A';
                            const oldWalk = obj.old_walk !== undefined ? obj.old_walk : 'N/A';
                            const newHome = obj.new_home !== undefined ? obj.new_home : obj.maxHomeCapacity;
                            const newWalk = obj.new_walk !== undefined ? obj.new_walk : obj.maxWalkingCapacity;

                            html += '<div style="display: grid; grid-template-columns: 1fr 1fr; gap: 1rem; grid-column: 1 / -1;">' +
                                    
                                    // OLD DATA COLUMN
                                    '<div style="background: #f1f5f9; padding: 12px; border-radius: 6px; border: 1px solid #cbd5e1;">' +
                                        '<h4 style="color:#64748b; font-size:0.75rem; margin:0 0 10px 0; font-weight:bold;">CURRENT LIMITS</h4>' +
                                        '<p style="margin:4px 0; font-size:0.9rem;"><b style="color:#475569;">Home Capacity:</b> ' + oldHome + ' Pets</p>' +
                                        '<p style="margin:4px 0; font-size:0.9rem;"><b style="color:#475569;">Walk Capacity:</b> ' + oldWalk + ' Dogs</p>' +
                                    '</div>' +

                                    // NEW DATA COLUMN
                                    '<div style="background: #fdf2f8; padding: 12px; border-radius: 6px; border: 1px solid #fbcfe8;">' +
                                        '<h4 style="color:#be185d; font-size:0.75rem; margin:0 0 10px 0; font-weight:bold;">REQUESTED LIMITS</h4>' +
                                        '<p style="margin:4px 0; font-size:0.9rem;"><b style="color:#831843;">Home Capacity:</b> ' + newHome + ' Pets</p>' +
                                        '<p style="margin:4px 0; font-size:0.9rem;"><b style="color:#831843;">Walk Capacity:</b> ' + newWalk + ' Dogs</p>' +
                                    '</div>' +
                                    '</div>';
                        }

                        container.innerHTML = html;
                        container.style.display = 'block'; // Make it visible
                    } catch (e) {
                        console.error("Failed to parse JSON for UI", e);
                    }
                });
            });
        </script>
    </body>
</html>