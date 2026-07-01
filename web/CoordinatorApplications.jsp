<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User" %>
<%@ page import="model.SitterApplication" %>
<%@ page import="java.util.List" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"COORDINATOR".equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    List<SitterApplication> pendingApps = (List<SitterApplication>) request.getAttribute("pendingApps");
%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="utf-8"/>
        <meta content="width=device-width, initial-scale=1.0" name="viewport"/>
        <title>Manage Applications - PawStay Admin</title>

        <link href="https://fonts.googleapis.com/css2?family=Manrope:wght@200..800&family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet"/>
        <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&display=swap" rel="stylesheet"/>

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
                <a class="nav-item" href="<%= request.getContextPath() %>/CoordinatorDashboard.jsp">
                    <span class="material-symbols-outlined icon-sm">group</span> Users
                </a>
                <a class="nav-item" href="<%= request.getContextPath() %>/CoordinatorVerification.jsp">
                    <span class="material-symbols-outlined icon-sm">verified</span> Service Verification
                </a>
                <a class="nav-item active" href="<%= request.getContextPath() %>/ManageApplications">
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
                    <h2 style="font-size: 1.5rem; font-weight: 700; color: var(--text-main);">Pending Sitter Applications</h2>
                    <p style="font-size: 0.875rem; color: var(--text-muted);">Review background details and approve new sitters for PawStay.</p>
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

                        <% if (pendingApps == null || pendingApps.isEmpty()) { %>
                        <div class="card card-padding text-center" style="padding: 4rem 2rem;">
                            <span class="material-symbols-outlined text-muted" style="font-size: 4rem;">task_alt</span>
                            <h3 class="font-bold text-xl mt-3">All Caught Up!</h3>
                            <p class="text-muted mt-1">There are no pending sitter applications to review.</p>
                        </div>

                        <% } else {
                            for (SitterApplication app : pendingApps) {
                        %>
                        <div class="card" style="border-left: 5px solid #f59e0b; box-shadow: 0 2px 4px rgba(0, 0, 0, 0.05); border-radius: 8px; overflow: hidden; background: white; transition: all 0.2s ease;">

                            <div class="card-padding" style="background-color: #ffffff; cursor: pointer; display: flex; justify-content: space-between; align-items: center; transition: background-color 0.2s;" onclick="toggleAccordion('app-<%= app.getDetailsId()%>')" onmouseover="this.style.backgroundColor = '#f8fafc'" onmouseout="this.style.backgroundColor = '#ffffff'">
                                <div style="display: flex; align-items: center; gap: 1rem;">
                                    <div style="width: 40px; height: 40px; background-color: #fef3c7; color: #d97706; border-radius: 50%; display: flex; justify-content: center; align-items: center;">
                                        <span class="material-symbols-outlined">person</span>
                                    </div>
                                    <div>
                                        <h3 class="font-bold text-lg" style="color: #1e293b; margin: 0;"><%= app.getSitterName()%></h3>
                                        <span class="text-sm text-muted">Applied: <%= app.getAppliedAt().toString().substring(0, 10)%></span>
                                    </div>
                                </div>

                                <div style="display: flex; align-items: center; gap: 0.75rem;">

                                    <button type="button" onclick="event.stopPropagation(); openConfirmModal('approve', '<%= app.getDetailsId()%>', '<%= app.getSitterId()%>', '<%= app.getSitterName().replace("'", "\\'")%>')" style="background-color: var(--color-success); color: white; border: none; padding: 0.4rem 0.8rem; border-radius: 6px; font-weight: bold; font-size: 0.85rem; display: flex; align-items: center; gap: 4px; cursor: pointer; transition: opacity 0.2s;" onmouseover="this.style.opacity = '0.8'" onmouseout="this.style.opacity = '1'">
                                        <span class="material-symbols-outlined" style="font-size: 1.1rem;">check_circle</span> Approve
                                    </button>

                                    <button type="button" onclick="event.stopPropagation(); openConfirmModal('reject', '<%= app.getDetailsId()%>', '<%= app.getSitterId()%>', '<%= app.getSitterName().replace("'", "\\'")%>')" style="background-color: white; border: 1px solid #ef4444; color: #ef4444; padding: 0.4rem 0.8rem; border-radius: 6px; font-weight: bold; font-size: 0.85rem; display: flex; align-items: center; gap: 4px; cursor: pointer; transition: background-color 0.2s;" onmouseover="this.style.backgroundColor = '#fef2f2'" onmouseout="this.style.backgroundColor = 'white'">
                                        <span class="material-symbols-outlined" style="font-size: 1.1rem;">cancel</span> Reject
                                    </button>

                                    <span id="icon-app-<%= app.getDetailsId()%>" class="material-symbols-outlined text-muted" style="transition: transform 0.3s ease; margin-left: 0.5rem;">expand_more</span>
                                </div>
                            </div>

                            <div id="app-<%= app.getDetailsId()%>" style="display: none; border-top: 1px solid var(--border-color); background-color: #fafafa; padding-bottom: 1rem;">
                                <div class="card-padding flex-col gap-3">
                                    <div>
                                        <span class="text-xs font-bold text-muted" style="text-transform: uppercase; letter-spacing: 0.5px;">Identity Card (IC) Number</span>
                                        <p class="font-bold mt-1" style="color: #0f172a; font-size: 1.1rem; background: #f1f5f9; padding: 0.5rem; border-radius: 6px; display: inline-block;"><%= app.getIcNumber()%></p>
                                    </div>

                                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 1rem;">
                                        <div>
                                            <span class="text-xs font-bold text-muted block mb-1" style="text-transform: uppercase;">Emergency Contact</span>
                                            <p class="font-bold" style="color: #334155;"><%= app.getEmergencyContact()%></p>
                                        </div>
                                    </div>

                                    <div>
                                        <span class="text-xs font-bold text-muted block mb-1" style="text-transform: uppercase;">Full Residential Address</span>
                                        <p style="color: #334155; line-height: 1.5; background: #ffffff; padding: 0.75rem; border: 1px solid #e2e8f0; border-radius: 6px;"><%= app.getFullAddress()%></p>
                                    </div>

                                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 1rem; margin-top: 0.5rem;">
                                        <div style="background: #f0fdf4; padding: 0.75rem; border: 1px solid #bbf7d0; border-radius: 6px;">
                                            <span class="text-xs font-bold text-muted block mb-1" style="text-transform: uppercase; color: #166534;">Requested Home Capacity</span>
                                            <p class="font-bold" style="color: #15803d; font-size: 1.1rem;"><%= app.getMaxHomeCapacity()%> Pets</p>
                                        </div>
                                        <div style="background: #f0fdf4; padding: 0.75rem; border: 1px solid #bbf7d0; border-radius: 6px;">
                                            <span class="text-xs font-bold text-muted block mb-1" style="text-transform: uppercase; color: #166534;">Requested Walk Capacity</span>
                                            <p class="font-bold" style="color: #15803d; font-size: 1.1rem;"><%= app.getMaxWalkingCapacity()%> Dogs/Walk</p>
                                        </div>
                                    </div>

                                    <div style="margin-top: 1rem;">
                                        <span class="text-xs font-bold text-muted block mb-2" style="text-transform: uppercase;">Environment Proofs</span>
                                        <div style="display: flex; gap: 12px; overflow-x: auto; padding-bottom: 8px; scrollbar-width: thin;">
                                            <%
                                                String proofs = app.getEnvironmentProofImage();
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
                                                <p class="text-sm font-bold" style="color: #dc2626; margin:0;">No proof images provided!</p>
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
        
        <!--//Confirmation message pop up-->
        <div id="adminConfirmModal" style="display: none; position: fixed; top: 0; left: 0; width: 100vw; height: 100vh; background-color: rgba(0, 0, 0, 0.5); z-index: 9999; justify-content: center; align-items: center; backdrop-filter: blur(2px);">
            <div style="background-color: var(--bg-body, #fff); padding: 2rem; border-radius: 12px; max-width: 420px; width: 90%; text-align: center; box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.1);">

                <div id="modalIconContainer" style="width: 60px; height: 60px; border-radius: 50%; display: flex; justify-content: center; align-items: center; margin: 0 auto 1rem auto; transition: all 0.3s;">
                    <span id="modalIcon" class="material-symbols-outlined" style="font-size: 32px;"></span>
                </div>

                <h2 id="modalTitle" style="font-weight: 800; font-size: 1.25rem; margin-bottom: 0.5rem; color: var(--text-main);">Confirm Action</h2>
                <p id="modalDesc" style="color: var(--text-muted); font-size: 0.95rem; line-height: 1.5; margin-bottom: 1.5rem;"></p>

                <form action="<%= request.getContextPath() %>/ManageApplications" method="POST" id="adminActionForm" style="display: flex; gap: 1rem; margin: 0;">
                    <input type="hidden" name="detailsId" id="modalDetailsId">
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
                    // Expand
                    detailsDiv.style.display = 'block';
                    iconSpan.style.transform = 'rotate(180deg)'; // Flip the arrow up
                } else {
                    // Collapse
                    detailsDiv.style.display = 'none';
                    iconSpan.style.transform = 'rotate(0deg)'; // Reset the arrow down
                }
            }

            // Existing Accordion Logic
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

            // NEW: Dynamic Modal Logic
            function openConfirmModal(actionType, detailsId, sitterId, sitterName) {
                // 1. Populate the hidden form inputs
                document.getElementById('modalDetailsId').value = detailsId;
                document.getElementById('modalSitterId').value = sitterId;
                document.getElementById('modalAction').value = actionType;

                // 2. Grab UI elements to style them
                const iconContainer = document.getElementById('modalIconContainer');
                const icon = document.getElementById('modalIcon');
                const title = document.getElementById('modalTitle');
                const desc = document.getElementById('modalDesc');
                const submitBtn = document.getElementById('modalSubmitBtn');

                // 3. Morph the modal based on "approve" or "reject"
                if (actionType === 'approve') {
                    iconContainer.style.backgroundColor = '#dcfce7';
                    iconContainer.style.color = '#16a34a';
                    icon.textContent = 'check_circle';

                    title.textContent = 'Approve Application?';
                    desc.innerHTML = 'Are you sure you want to approve <b>' + sitterName + '</b> to become a verified PawStay sitter?';

                    submitBtn.style.backgroundColor = 'var(--color-success)';
                    submitBtn.textContent = 'Yes, Approve';
                } else {
                    iconContainer.style.backgroundColor = '#fef2f2';
                    iconContainer.style.color = '#dc2626';
                    icon.textContent = 'cancel';

                    title.textContent = 'Reject Application?';
                    desc.innerHTML = 'Are you sure you want to reject <b>' + sitterName + '</b>? They will be locked out until they correct and resubmit their details.';

                    submitBtn.style.backgroundColor = '#dc2626';
                    submitBtn.textContent = 'Yes, Reject';
                }

                // 4. Show the modal
                document.getElementById('adminConfirmModal').style.display = 'flex';
            }

            function closeConfirmModal() {
                document.getElementById('adminConfirmModal').style.display = 'none';
            }
        </script>
    </body>
</html>