<%@ page import="model.User" %>
<%@ page import="model.User" %>
<%@ page import="dao.NotificationDAO" %>
<%@ page import="model.Notification" %>
<%@ page import="java.util.List" %>
<%
    // Ensure we have a user object
    User user = (User) session.getAttribute("user");
    String userRole = (user != null) ? user.getRole() : "";

    // Fetch notifications if a user is logged in
    List<Notification> unreadNotifications = null;
    int unreadCount = 0;

    if (user != null) {
        NotificationDAO notifDAO = new NotificationDAO();
        unreadNotifications = notifDAO.getUnreadNotificationsByUserId(user.getUserId());
        if (unreadNotifications != null) {
            unreadCount = unreadNotifications.size();
        }
    }
%>
<nav class="navbar">
    <div class="container flex-row justify-between w-full">
        <!-- Left Side: Logo & Search -->
        <div class="flex-row" style="gap: 2.5rem;">
            <!-- Logo -->
            <div class="flex-row gap-2">
                <div class="nav-icon flex-row justify-center">
                    <span class="material-symbols-outlined">pets</span>
                </div>
                <span style="font-size: 1.25rem; font-weight: 800; color: var(--text-main);">PawStay</span>
            </div>

        </div>

        <!-- Right Side: Links & Profile -->
        <div class="flex-row gap-2">
            <!-- Nav Links (Visible on Large Screens) -->
            <div class="hidden-mobile flex-row gap-2" style="margin-right: 1.5rem;">
                <% if ("OWNER".equals(userRole)) { %>
                <a href="<%= request.getContextPath() %>/OwnerDashboard.jsp" class="tab-link" style="color: var(--text-muted);">Home</a>
                <a href="<%= request.getContextPath() %>/SearchListings" class="tab-link" style="color: var(--text-muted);">Services</a>
                <a href="<%= request.getContextPath() %>/manage_pets.jsp" class="tab-link" style="color: var(--text-muted);">Manage Pets</a>
                <a href="<%= request.getContextPath() %>/BookingServlet" class="tab-link" style="color: var(--text-muted);">Bookings</a>
                <% } else if ("SITTER".equals(userRole)) { %>
                <a href="<%= request.getContextPath() %>/SitterDashboard.jsp" class="tab-link" style="color: var(--text-muted);">Dashboard</a>
                <a href="<%= request.getContextPath() %>/ViewListings.jsp" class="tab-link" style="color: var(--text-muted);">My Service</a>
                <a href="<%= request.getContextPath() %>/BookingServlet" class="tab-link" style="color: var(--text-muted);">Bookings</a>
                <% }%>
            </div>

            <!-- Profile Actions -->
            <div class="flex-row gap-2" style="border-left: 1px solid var(--border-color); padding-left: 1.5rem;">
                <% if (user != null) { %>
                <div style="position: relative; display: inline-block; margin-right: 1.5rem;">

                    <button id="notificationBell" style="background: none; border: none; cursor: pointer; position: relative; padding: 0.5rem; display: flex; align-items: center;">
                        <span class="material-symbols-outlined icon-md text-muted">notifications</span>

                        <% if (unreadCount > 0) {%>
                        <span style="position: absolute; top: 0px; right: 0px; background-color: #ef4444; color: white; border-radius: 50%; width: 18px; height: 18px; font-size: 10px; font-weight: bold; display: flex; align-items: center; justify-content: center; border: 2px solid #fff;">
                            <%= unreadCount%>
                        </span>
                        <% } %>
                    </button>

                    <div id="notificationDropdown" style="display: none; position: absolute; top: 120%; right: 0; width: 320px; background-color: var(--bg-body, #ffffff); border: 1px solid var(--border-color, #e2e8f0); border-radius: 12px; box-shadow: 0 10px 25px rgba(0,0,0,0.1); z-index: 1000; overflow: hidden;">

                        <div style="padding: 1rem; border-bottom: 1px solid var(--border-color); background-color: #f8fafc; display: flex; justify-content: space-between; align-items: center;">
                            <h4 style="margin: 0; font-size: 1rem; font-weight: 700;">Notifications</h4>
                            <% if (unreadCount > 0) { %>
                            <span id="markAllReadBtn" style="font-size: 0.75rem; color: var(--color-primary); font-weight: bold; cursor: pointer;">Mark all as read</span>
                            <% } %>
                        </div>

                        <div style="max-height: 300px; overflow-y: auto;">
                            <% if (unreadCount == 0) { %>
                            <div style="padding: 2rem 1rem; text-align: center; color: #64748b;">
                                <span class="material-symbols-outlined" style="font-size: 2rem; opacity: 0.5; margin-bottom: 0.5rem;">notifications_paused</span>
                                <p style="margin: 0; font-size: 0.85rem;">You're all caught up!</p>
                            </div>
                            <% } else {
                                for (Notification notif : unreadNotifications) {%>
                            <div style="padding: 1rem; border-bottom: 1px solid #f1f5f9; cursor: pointer; transition: background 0.2s;" onmouseover="this.style.backgroundColor = '#f8fafc'" onmouseout="this.style.backgroundColor = 'transparent'">
                                <p style="margin: 0; font-size: 0.85rem; color: var(--text-main); line-height: 1.4;">
                                    <%= notif.getMessage()%>
                                </p>
                                <span style="display: block; margin-top: 0.4rem; font-size: 0.7rem; color: #94a3b8; font-weight: bold;">
                                    <%= notif.getCreatedAt()%>
                                </span>
                            </div>
                            <%  }
                                } %>
                        </div>
                    </div>
                </div>
                <% }%>

                <!-- NEW: Edit Profile Link -->
                <a href="<%= request.getContextPath() %>/manage_profile.jsp" class="btn btn-outline btn-sm" style="font-size: 0.875rem; font-weight: 600; color: var(--text-muted); margin-left: 0.5rem; display: flex; align-items: center; gap: 0.5rem; padding: 0.4rem 0.8rem;">
                    <span class="material-symbols-outlined icon-sm">person</span>
                    <span class="hidden-mobile" style="color: var(--text-main);"><%= user.getName()%></span>
                    <span class="hidden-mobile badge" style="background-color: <%= "SITTER".equals(user.getRole()) ? "#dcfce7" : "#e0e7ff"%>;
                          color: <%= "SITTER".equals(user.getRole()) ? "#16a34a" : "#4f46e5"%>;
                          font-size: 0.7rem; padding: 0.15rem 0.4rem; border-radius: 999px; font-weight: 800; border: none;">
                        <%= user.getRole()%>
                    </span>
                </a>                

                <!-- Explicit Log Out link -->
                <a href="<%= request.getContextPath() %>/LogoutServlet" style="font-size: 0.875rem; font-weight: 600; color: var(--text-muted); margin-left: 0.5rem;">Log Out</a>
            </div>
        </div>
    </div>
</nav>


<script>
    //For notification dropdown animation
    document.addEventListener("DOMContentLoaded", function () {
        const bellBtn = document.getElementById('notificationBell');
        const dropdown = document.getElementById('notificationDropdown');
        const markReadBtn = document.getElementById('markAllReadBtn');

        if (bellBtn && dropdown) {
            // Toggle dropdown when bell is clicked
            bellBtn.addEventListener('click', function (e) {
                e.stopPropagation(); // Prevents click from bubbling to document
                dropdown.style.display = dropdown.style.display === 'block' ? 'none' : 'block';
            });

            // Close dropdown if user clicks anywhere else on the page
            document.addEventListener('click', function (e) {
                if (!dropdown.contains(e.target) && e.target !== bellBtn) {
                    dropdown.style.display = 'none';
                }
            });
        }

        // NEW: Handle "Mark all as read" click
        if (markReadBtn) {
            markReadBtn.addEventListener('click', function (e) {
                e.stopPropagation(); // Keep dropdown open while processing

                // Send a silent POST request to our new Servlet
                fetch('notifications?action=markAllRead', {
                    method: 'POST'
                })
                        .then(response => {
                            if (response.ok) {
                                // 1. Hide the red badge on the bell
                                const badge = document.querySelector('#notificationBell span:nth-child(2)');
                                if (badge)
                                    badge.style.display = 'none';

                                // 2. Hide the "Mark all as read" button itself
                                markReadBtn.style.display = 'none';

                                // 3. Clear the notifications list and show the empty state message
                                const notifListContainer = dropdown.querySelector('div:nth-child(2)');
                                notifListContainer.innerHTML = `
                            <div style="padding: 2rem 1rem; text-align: center; color: #64748b;">
                                <span class="material-symbols-outlined" style="font-size: 2rem; opacity: 0.5; margin-bottom: 0.5rem;">notifications_paused</span>
                                <p style="margin: 0; font-size: 0.85rem;">You're all caught up!</p>
                            </div>
                        `;
                            }
                        })
                        .catch(error => console.error('Error marking notifications as read:', error));
            });
        }
    });
</script>