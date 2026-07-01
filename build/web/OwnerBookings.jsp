<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User" %>
<%@ page import="model.Booking" %>
<%@ page import="dao.ReviewDAO" %>
<%@ page import="java.util.List" %>

<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"OWNER".equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    List<Booking> bookings = (List<Booking>) request.getAttribute("bookings");
%>

<!DOCTYPE html>
<html class="light" lang="en">
    <head>
        <meta charset="utf-8"/>
        <meta content="width=device-width, initial-scale=1.0" name="viewport"/>
        <title>My Bookings - PawStay</title>

        <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;700;800&family=Noto+Sans:wght@400;500;700&display=swap" rel="stylesheet"/>
        <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&display=swap" rel="stylesheet"/>

        <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">

    </head>
    <body>
        <div class="page-wrapper">
            <jsp:include page="navbar.jsp" />

            <main class="container main-content" style="width: 100%; max-width: 1200px; margin: 2rem auto; display: grid; grid-template-columns: 380px 1fr; gap: 2rem; align-items: start;">

                <div class="flex-col gap-3">

                    <div style="margin-bottom: 0.5rem;">
                        <h3 class="font-bold text-2xl">My Bookings</h3>
                        <p class="text-sm text-muted mt-1">Manage payments, drop-offs, and reviews.</p>
                    </div>

                    <div class="flex-row gap-2" style="background: var(--bg-body); padding: 4px; border-radius: 8px; border: 1px solid var(--border-color);">
                        <button class="tab-btn btn btn-sm active" onclick="filterTabs('Action', this)" style="flex: 1; background: white; color: var(--text-main); font-weight: 700; box-shadow: 0 1px 2px rgba(0,0,0,0.05);">Action</button>
                        <button class="tab-btn btn btn-sm" onclick="filterTabs('Upcoming', this)" style="flex: 1; background: transparent; color: var(--text-muted); border: none; font-weight: 600;">Upcoming</button>
                        <button class="tab-btn btn btn-sm" onclick="filterTabs('Past', this)" style="flex: 1; background: transparent; color: var(--text-muted); border: none; font-weight: 600;">Past</button>
                    </div>

                    <div class="flex-col gap-2 scroll-list mt-2">
                        <%
                            if (bookings == null || bookings.isEmpty()) {
                        %>
                        <div class="text-center py-4" style="background: white; border-radius: 12px; border: 1px dashed var(--border-color);">
                            <span class="material-symbols-outlined text-muted" style="font-size: 2rem;">receipt_long</span>
                            <p class="text-sm font-bold mt-2">No bookings found.</p>
                            <a href="<%= request.getContextPath() %>/SearchListings" class="btn btn-sm mt-3" style="background-color: var(--color-primary); color: white;">Find a Sitter</a>
                        </div>
                        <%
                        } else {
                            for (int i = 0; i < bookings.size(); i++) {
                                Booking b = bookings.get(i);
                                String status = b.getStatus();

                                String badgeBg = "#f1f5f9";
                                String badgeColor = "#475569";
                                String badgeText = status;
                                String tabCategory = "Past";

                                // FIX APPLIED HERE: "Awaiting Payment"
                                if ("Pending".equals(status)) {
                                    badgeBg = "#fef3c7";
                                    badgeColor = "#d97706";
                                    badgeText = "Pending Sitter";
                                    tabCategory = "Upcoming";
                                } else if ("Awaiting Payment".equals(status)) {
                                    badgeBg = "#dbeafe";
                                    badgeColor = "#1e3a8a";
                                    badgeText = "Needs Payment";
                                    tabCategory = "Action";
                                } else if ("Confirmed".equals(status)) {
                                    badgeBg = "#ecfdf5";
                                    badgeColor = "#059669";
                                    badgeText = "Ready for Drop-off";
                                    tabCategory = "Action";
                                } else if ("Pending Handoff".equals(status)) {
                                    badgeBg = "#fef3c7";
                                    badgeColor = "#d97706";
                                    badgeText = "Awaiting Sitter";
                                    tabCategory = "Upcoming";
                                } else if ("In Progress".equals(status)) {
                                    badgeBg = "#eff6ff";
                                    badgeColor = "#1d4ed8";
                                    tabCategory = "Upcoming";
                                } else if ("Completed".equals(status)) {
                                    badgeBg = "#ecfdf5";
                                    badgeColor = "#059669";
                                } else if ("Rejected".equals(status)) {
                                    badgeBg = "#fee2e2";
                                    badgeColor = "#991b1b";
                                }

                                String isSelected = (i == 0) ? "selected" : "";
                                String sitterInitial = (b.getSitterName() != null && !b.getSitterName().isEmpty()) ? b.getSitterName().substring(0, 1).toUpperCase() : "?";
                        %>
                        <div class="list-item <%= isSelected%> filter-<%= tabCategory%> flex-col gap-2" onclick="selectBooking('<%= b.getBookingId()%>', this)">
                            <div class="flex-row justify-between align-center">
                                <span class="font-bold text-sm text-muted"><%=new java.text.SimpleDateFormat("MMM dd, h:mm a").format(b.getStartDate())%></span>
                                <span class="badge" style="background-color: <%= badgeBg%>; color: <%= badgeColor%>; font-size: 0.65rem; padding: 2px 6px; text-transform: uppercase;"><%= badgeText%></span>
                            </div>
                            <div class="flex-row gap-3 align-center">
                                <div style="width: 40px; height: 40px; min-width: 40px; border-radius: 50%; background: var(--color-primary); color: white; display: flex; align-items: center; justify-content: center; font-weight: bold;">
                                    <%= sitterInitial%>
                                </div>
                                <div class="flex-col">
                                    <span class="font-bold truncate" style="max-width: 180px;">Sitter: <%= b.getSitterName()%></span>
                                    <span class="text-xs text-muted truncate" style="max-width: 180px;">Pet: <%= b.getPetName()%></span>
                                </div>
                            </div>
                        </div>
                        <%      }
                            }
                        %>
                    </div>
                </div>

                <div class="detail-pane card" style="border: 1px solid var(--border-color); border-radius: 12px; overflow: hidden; box-shadow: 0 10px 15px -3px rgba(0, 0, 0, 0.05); min-height: 500px;">

                    <%
                        if (bookings == null || bookings.isEmpty()) {
                    %>
                    <div style="padding: 4rem; text-align: center; color: var(--text-muted);">Select a booking to view details.</div>
                    <%
                    } else {
                        for (int i = 0; i < bookings.size(); i++) {
                            Booking b = bookings.get(i);
                            String displayStyle = (i == 0) ? "block" : "none";

                            String status = b.getStatus();
                            String badgeBg = "#f1f5f9";
                            String badgeColor = "#475569";
                            String badgeText = status;

                            // FIX APPLIED HERE: "Awaiting Payment"
                            if ("Pending".equals(status)) {
                                badgeBg = "#fef3c7";
                                badgeColor = "#d97706";
                                badgeText = "Pending Approval";
                            } else if ("Awaiting Payment".equals(status)) {
                                badgeBg = "#dbeafe";
                                badgeColor = "#1e3a8a";
                                badgeText = "Action Required";
                            } else if ("Confirmed".equals(status)) {
                                badgeBg = "#ecfdf5";
                                badgeColor = "#059669";
                            } else if ("Pending Handoff".equals(status)) {
                                badgeBg = "#fef3c7";
                                badgeColor = "#d97706";
                            } else if ("In Progress".equals(status)) {
                                badgeBg = "#eff6ff";
                                badgeColor = "#1d4ed8";
                            } else if ("Completed".equals(status)) {
                                badgeBg = "#ecfdf5";
                                badgeColor = "#059669";
                            } else if ("Rejected".equals(status)) {
                                badgeBg = "#fee2e2";
                                badgeColor = "#991b1b";
                            }
                    %>
                    <div id="detail-<%= b.getBookingId()%>" class="booking-detail-content fade-in" style="display: <%= displayStyle%>;">

                        <div class="flex-row justify-between align-center" style="padding: 1.5rem 2rem; background-color: var(--color-primary); color: white; border-bottom: 1px solid rgba(255,255,255,0.1);">
                            <div class="flex-col">
                                <span style="font-weight: 800; font-size: 0.85rem; letter-spacing: 0.05em; opacity: 0.8;"><%=b.getServiceName()%></span>
                                <h2 style="margin: 0; font-size: 1.75rem; font-weight: 800;"><%= b.getSitterName()%></h2>
                            </div>
                            <div class="text-right">
                                <span class="badge" style="background-color: <%= badgeBg%>; color: <%= badgeColor%>; font-size: 0.8rem; font-weight: 800; padding: 0.4rem 1rem; border-radius: 9999px; text-transform: uppercase;">
                                    <%= badgeText%>
                                </span>
                            </div>
                        </div>

                        <div style="padding: 2rem; display: flex; flex-direction: column; gap: 2rem;">

                            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 1.5rem;">
                                <div class="flex-col" style="background: #f8fafc; padding: 1rem; border-radius: 8px; border: 1px solid var(--border-color);">
                                    <span class="text-xs text-muted font-bold" style="text-transform: uppercase;">Total Cost</span>
                                    <span class="font-bold text-2xl" style="color: var(--text-main);">RM <%= String.format("%.2f", b.getTotalPrice())%></span>
                                </div>
                                <div class="flex-col" style="background: #f8fafc; padding: 1rem; border-radius: 8px; border: 1px solid var(--border-color);">
                                    <span class="text-xs text-muted font-bold" style="text-transform: uppercase;">Schedule</span>
                                    <div class="flex-row align-center gap-1 font-bold text-sm mt-1">
                                        <span class="material-symbols-outlined icon-sm text-muted">login</span> <%= new java.text.SimpleDateFormat("MMM dd, h:mm a").format(b.getStartDate())%>
                                    </div>
                                    <div class="flex-row align-center gap-1 font-bold text-sm mt-1">
                                        <span class="material-symbols-outlined icon-sm text-muted">logout</span> <%= new java.text.SimpleDateFormat("MMM dd, h:mm a").format(b.getEndDate())%>
                                    </div>
                                </div>
                            </div>

                            <div style="border: 1px solid var(--border-color); border-radius: 12px; background-color: white; padding: 1.5rem; margin-bottom: 0.5rem; box-shadow: 0 1px 3px rgba(0,0,0,0.02);">
                                <h4 class="font-bold text-sm text-muted mb-4" style="text-transform: uppercase; letter-spacing: 0.05em;">Service Details</h4>

                                <div class="flex-row gap-4 align-center">
                                    <div style="width: 56px; height: 56px; border-radius: 50%; background: #e2e8f0; display: flex; align-items: center; justify-content: center; flex-shrink: 0; margin-right: 10px; margin-top: 10px;">
                                        <span class="material-symbols-outlined" style="font-size: 28px; color: #64748b;">person</span>
                                    </div>
                                    <div style="display: flex; flex-direction: column; justify-content: center;">
                                        <span class="font-bold text-xl" style="color: var(--text-main); line-height: 1.2; margin-bottom: 4px;">Sitter: <%= b.getSitterName()%></span>
                                        <span class="text-sm text-muted" style="line-height: 1.4;">
                                            Pet involved: <span class="font-bold" style="color: var(--text-main);"><%= b.getPetName()%></span>
                                        </span>
                                    </div>
                                </div>
                            </div>

                            <%
                                if ("Completed".equals(status)) {
                                    ReviewDAO rDAO = new ReviewDAO();
                                    if (!rDAO.hasReviewByType(b.getBookingId(), "Public")) {
                            %>
                            <div style="border: 1px solid var(--border-color); border-radius: 12px; background-color: #f8fafc; padding: 1.5rem; box-shadow: 0 1px 3px rgba(0,0,0,0.02);">
                                <div class="flex-row align-center gap-2 mb-2">
                                    <span class="material-symbols-outlined" style="color: #f59e0b;">star</span>
                                    <h4 class="font-bold text-md" style="color: #1e293b; margin: 0;">Rate your experience</h4>
                                </div>
                                <p class="text-sm text-muted mb-3">Help others by leaving a public review for <%= b.getSitterName()%>.</p>

                                <form action="<%= request.getContextPath() %>/SubmitReview" method="POST" class="flex-col gap-3" style="margin: 0;">
                                    <input type="hidden" name="bookingId" value="<%= b.getBookingId()%>">
                                    <input type="hidden" name="listingId" value="<%= b.getListingId()%>">
                                    <input type="hidden" name="type" value="Public">

                                    <select name="rating" class="form-control" required style="padding: 0.6rem; border-radius: 6px; border: 1px solid var(--border-color);">
                                        <option value="" disabled selected>Select a rating...</option>
                                        <option value="5">⭐⭐⭐⭐⭐ (5/5) - Excellent</option>
                                        <option value="4">⭐⭐⭐⭐ (4/5) - Very Good</option>
                                        <option value="3">⭐⭐⭐ (3/5) - Average</option>
                                        <option value="2">⭐⭐ (2/5) - Poor</option>
                                        <option value="1">⭐ (1/5) - Terrible</option>
                                    </select>

                                    <textarea name="text" class="form-control" rows="3" placeholder="Write your feedback here..." required style="resize: none; border-radius: 6px; padding: 0.6rem; border: 1px solid var(--border-color);"></textarea>

                                    <button type="submit" class="btn font-bold text-sm" style="background-color: var(--color-primary); color: white; padding: 0.8rem; border-radius: 6px; align-self: flex-end;">
                                        Submit Public Review
                                    </button>
                                </form>
                            </div>
                            <%      } else { %>
                            <div class="text-center py-4" style="background: #f0fdf4; border-radius: 12px; border: 1px solid #bbf7d0;">
                                <span class="material-symbols-outlined" style="font-size: 2rem; color: #22c55e;">rate_review</span>
                                <p class="text-sm font-bold mt-2" style="color: #166534;">Review Submitted. Thank you!</p>
                            </div>
                            <%      }
                                }
                            %>

                        </div>

                        <div style="padding: 1.5rem 2rem; border-top: 1px solid var(--border-color); background-color: #f8fafc;">

                            <% if ("Awaiting Payment".equals(status)) {%>
                            <div class="flex-row justify-between align-center">
                                <span style="font-size: 0.85rem; color: #64748b; font-weight: 600;">Action Required</span>
                                <form action="<%= request.getContextPath() %>/CheckoutServlet" method="POST" style="margin: 0;">
                                    <input type="hidden" name="bookingId" value="<%= b.getBookingId()%>">
                                    <button type="submit" class="btn font-bold" style="background-color: var(--color-primary); color: white; padding: 0.8rem 1.5rem;">
                                        Pay RM <%= String.format("%.2f", b.getTotalPrice())%> Now
                                    </button>
                                </form>
                            </div>

                            <% } else if ("Pending".equals(status)) { %>
                            <div class="text-center text-sm text-muted font-bold" style="padding: 0.8rem;">
                                <span class="material-symbols-outlined icon-sm" style="vertical-align: middle;">hourglass_empty</span> Awaiting Sitter to Accept
                            </div>

                            <% } else if ("Confirmed".equals(status)) {
                                boolean isReady = !new java.sql.Timestamp(System.currentTimeMillis()).before(b.getStartDate());
                            %>
                            <div class="flex-row justify-between align-center">
                                <span style="font-size: 0.85rem; color: #64748b; font-weight: 600;">Update Status</span>
                                <form action="<%= request.getContextPath() %>/Handshake" method="POST" style="margin: 0;">
                                    <input type="hidden" name="bookingId" value="<%= b.getBookingId()%>">
                                    <button type="submit" class="btn font-bold" 
                                            style="background-color: <%= isReady ? "var(--color-primary)" : "#94a3b8"%>; color: white; padding: 0.8rem 1.5rem; display: flex; align-items: center; gap: 8px; cursor: <%= isReady ? "pointer" : "not-allowed"%>;"
                                            <%= isReady ? "" : "disabled"%>>
                                        <span class="material-symbols-outlined"><%= isReady ? "front_hand" : "lock_clock"%></span> 
                                        <%= isReady ? "I Have Dropped Off My Pet" : "Drop Off Opens: " + b.getStartDate().toString().substring(0, 16)%>
                                    </button>
                                </form>
                            </div>

                            <% } else if ("Pending Handoff".equals(status)) {%>
                            <div class="text-center text-sm text-muted font-bold" style="padding: 0.8rem; background: white; border-radius: 8px; border: 1px dashed #cbd5e1;">
                                <span class="material-symbols-outlined icon-sm" style="vertical-align: middle;">hourglass_empty</span> Waiting for Sitter to confirm receipt...
                            </div>

                            <% } else if ("In Progress".equals(status)) {%>
                            <div class="text-center text-sm font-bold" style="padding: 0.8rem; background-color: #eff6ff; color: #1d4ed8; border-radius: 8px; border: 1px solid #bfdbfe;">
                                <span class="material-symbols-outlined icon-sm" style="vertical-align: middle;">sync</span> Service is in progress!
                            </div>

                            <% } else if ("Completed".equals(status) || "Rejected".equals(status)) { %>
                            <div class="text-center text-sm font-bold text-muted">No further action required.</div>
                            <% } %>

                        </div>

                    </div>
                    <%      }
                        }
                    %>
                </div>
            </main>
        </div>

        <jsp:include page="footer.jsp" />

        <script>
            function selectBooking(bookingId, element) {
                document.querySelectorAll('.list-item').forEach(item => {
                    item.classList.remove('selected');
                    item.style.backgroundColor = 'white';
                    item.style.borderColor = 'var(--border-color)';
                    item.style.borderLeft = '1px solid var(--border-color)';
                });

                element.classList.add('selected');
                element.style.backgroundColor = '#f0fdf4';
                element.style.borderColor = 'var(--color-success)';
                element.style.borderLeft = '4px solid var(--color-success)';

                document.querySelectorAll('.booking-detail-content').forEach(content => {
                    content.style.display = 'none';
                });

                const targetContent = document.getElementById('detail-' + bookingId);
                if (targetContent) {
                    targetContent.style.display = 'block';
                }
            }

            function filterTabs(category, buttonElement) {
                document.querySelectorAll('.tab-btn').forEach(btn => {
                    btn.style.background = 'transparent';
                    btn.style.color = 'var(--text-muted)';
                    btn.style.boxShadow = 'none';
                    btn.style.backgroundColor = 'transparent';
                });

                buttonElement.style.background = 'white';
                buttonElement.style.color = 'var(--text-main)';
                buttonElement.style.boxShadow = '0 1px 2px rgba(0,0,0,0.05)';

                document.querySelectorAll('.list-item').forEach(item => {
                    if (category === 'All' || item.classList.contains('filter-' + category)) {
                        item.style.display = 'flex';
                    } else {
                        item.style.display = 'none';
                    }
                });
            }
        </script>
    </body>
</html>