<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User" %>
<%@ page import="model.Booking" %>
<%@ page import="dao.ReviewDAO" %>
<%@ page import="model.Review" %>
<%@ page import="java.util.List" %>

<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"SITTER".equals(user.getRole())) {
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
        <title>Manage Bookings - PawStay</title>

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
                        <h3 class="font-bold text-2xl">Inbox & Bookings</h3>
                        <p class="text-sm text-muted mt-1">Select a booking to manage it.</p>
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
                            <span class="material-symbols-outlined text-muted" style="font-size: 2rem;">calendar_month</span>
                            <p class="text-sm font-bold mt-2">No bookings yet.</p>
                        </div>
                        <%
                        } else {
                            for (int i = 0; i < bookings.size(); i++) {
                                Booking b = bookings.get(i);
                                String status = b.getStatus();

                                // Determine Badge Styling
                                String badgeBg = "#f1f5f9";
                                String badgeColor = "#475569";
                                String badgeText = status;
                                String tabCategory = "Past";

                                if ("Pending".equals(status)) {
                                    badgeBg = "#fef3c7";
                                    badgeColor = "#d97706";
                                    badgeText = "Pending Request";
                                    tabCategory = "Action";
                                } else if ("Awaiting Payment".equals(status)) {
                                    badgeBg = "#dbeafe";
                                    badgeColor = "#1e3a8a";
                                    tabCategory = "Upcoming";
                                } else if ("Confirmed".equals(status)) {
                                    badgeBg = "#ecfdf5";
                                    badgeColor = "#059669";
                                    tabCategory = "Upcoming";
                                } else if ("Pending Handoff".equals(status)) {
                                    badgeBg = "#fef3c7";
                                    badgeColor = "#d97706";
                                    badgeText = "Drop-off";
                                    tabCategory = "Action";
                                } else if ("In Progress".equals(status)) {
                                    badgeBg = "#eff6ff";
                                    badgeColor = "#1d4ed8";
                                    tabCategory = "Action";
                                } else if ("Completed".equals(status)) {
                                    badgeBg = "#ecfdf5";
                                    badgeColor = "#059669";
                                } else if ("Rejected".equals(status)) {
                                    badgeBg = "#fee2e2";
                                    badgeColor = "#991b1b";
                                }

                                String isSelected = (i == 0) ? "selected" : "";
                                String petInitial = (b.getPetName() != null && !b.getPetName().isEmpty()) ? b.getPetName().substring(0, 1).toUpperCase() : "?";
                        %>
                        <div class="list-item <%= isSelected%> filter-<%= tabCategory%> flex-col gap-2" onclick="selectBooking('<%= b.getBookingId()%>', this)">
                            <div class="flex-row justify-between align-center">
                                <span class="font-bold text-sm text-muted"><%= b.getStartDate().toString().substring(0, 16) %></span>
                                <span class="badge" style="background-color: <%= badgeBg%>; color: <%= badgeColor%>; font-size: 0.65rem; padding: 2px 6px; text-transform: uppercase;"><%= badgeText%></span>
                            </div>
                            <div class="flex-row gap-3 align-center">
                                <div style="width: 40px; height: 40px; min-width: 40px; border-radius: 50%; background: var(--color-primary); color: white; display: flex; align-items: center; justify-content: center; font-weight: bold;">
                                    <%= petInitial%>
                                </div>
                                <div class="flex-col">
                                    <span class="font-bold truncate" style="max-width: 180px;"><%= b.getPetName()%></span>
                                    <span class="text-xs text-muted truncate" style="max-width: 180px;">Owner: <%= b.getOwnerName()%></span>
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

                            ReviewDAO careDAO = new ReviewDAO();
                            String careInfo = careDAO.getPetCareInstructions(b.getBookingId());
                            List<Review> secretNotes = careDAO.getPrivateNotesForPet(b.getPetName(), b.getOwnerName());

                            String status = b.getStatus();
                            String badgeBg = "#f1f5f9";
                            String badgeColor = "#475569";
                            String badgeText = status;
                            if ("Pending".equals(status)) {
                                badgeBg = "#fef3c7";
                                badgeColor = "#d97706";
                                badgeText = "Pending Request";
                            } else if ("Awaiting Payment".equals(status)) {
                                badgeBg = "#dbeafe";
                                badgeColor = "#1e3a8a";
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
                                <span style="font-weight: 800; font-size: 0.85rem; letter-spacing: 0.05em; opacity: 0.8;">BOOKING #<%= b.getBookingId()%></span>
                                <h2 style="margin: 0; font-size: 1.75rem; font-weight: 800;"><%= b.getServiceName()%></h2>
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
                                    <span class="text-xs text-muted font-bold" style="text-transform: uppercase;">Total Price</span>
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

                            <div style="border: 1px solid var(--border-color); border-radius: 12px; background-color: white; padding: 1.5rem; margin-bottom: 1.5rem; box-shadow: 0 1px 3px rgba(0,0,0,0.02);">

                                <h4 class="font-bold text-sm text-muted mb-4" style="text-transform: uppercase; letter-spacing: 0.05em;margin-bottom: 10px">Client Profile</h4>

                                <div class="flex-row gap-4 align-center mb-4">
                                    <div style="width: 56px; height: 56px; border-radius: 50%; background: #e2e8f0; display: flex; align-items: center; justify-content: center; flex-shrink: 0; margin-right: 10px;">
                                        <span class="material-symbols-outlined" style="font-size: 28px; color: #64748b;">pets</span>
                                    </div>

                                    <div style="display: flex; flex-direction: column; justify-content: center;">
                                        <span class="font-bold text-xl" style="color: var(--text-main); line-height: 1.2; margin-bottom: 4px;"><%= b.getPetName()%></span>

                                        <span class="text-sm text-muted" style="line-height: 1.4;">
                                            Owner: <span class="font-bold" style="color: var(--text-main);"><%= b.getOwnerName()%></span>
                                        </span>
                                    </div>
                                </div>

                                <div style="background: #f0fdf4; border-left: 4px solid #22c55e; padding: 1rem; border-radius: 0 8px 8px 0; margin-top: 10px">
                                    <p class="text-sm font-bold" style="color: #166534; line-height: 1.5; margin: 0; display: flex; align-items: flex-start; gap: 8px;">
                                        <span class="material-symbols-outlined icon-sm" style="margin-top: 2px;">medical_information</span>
                                        <span><%= careInfo%></span>
                                    </p>
                                </div>
                            </div>

                            <div style="border: 1px solid var(--border-color); border-radius: 12px; background-color: white; box-shadow: 0 1px 3px rgba(0,0,0,0.02); overflow: hidden; margin-bottom: 1.5rem;">

                                <button type="button" onclick="toggleHistory('<%= b.getBookingId()%>')" style="width: 100%; padding: 1.25rem 1.5rem; cursor: pointer; display: flex; justify-content: space-between; align-items: center; background: #f8fafc; border: none; outline: none; font-family: inherit;">
                                    <div style="display: flex; align-items: center; gap: 8px; font-size: 0.85rem; font-weight: 700; text-transform: uppercase; letter-spacing: 0.05em; color: var(--text-main);">
                                        <span class="material-symbols-outlined icon-sm text-muted">history</span>
                                        Behavioral History
                                    </div>
                                    <span id="history-arrow-<%= b.getBookingId()%>" class="material-symbols-outlined text-muted" style="transition: transform 0.2s ease;">expand_more</span>
                                </button>

                                <div id="history-content-<%= b.getBookingId()%>" style="display: none; padding: 1.5rem; border-top: 1px solid var(--border-color);">
                                    <div class="flex-col gap-3">
                                        <% if (secretNotes == null || secretNotes.isEmpty()) { %>
                                        <div class="text-center py-3" style="background: var(--bg-body); border-radius: 8px; border: 1px dashed #cbd5e1;">
                                            <p class="text-xs text-muted font-bold mt-1">No behavioral history yet.</p>
                                        </div>
                                        <% } else {
                                            for (Review note : secretNotes) {%>
                                        <div style="background: white; border-left: 3px solid #f59e0b; padding: 1rem; border-radius: 0 8px 8px 0; border-top: 1px solid var(--border-color); border-right: 1px solid var(--border-color); border-bottom: 1px solid var(--border-color); box-shadow: 0 1px 2px rgba(0,0,0,0.02);">
                                            <div class="flex-row justify-between align-center mb-1">
                                                <span class="font-bold text-xs" style="color: #92400e;">Sitter: <%= note.getAuthorName()%></span>
                                                <span class="text-xs" style="color: #b45309;"><%= note.getCreatedAt().toString().substring(0, 10)%></span>
                                            </div>
                                            <p class="text-sm" style="color: #78350f; line-height: 1.4; margin: 0;"><%= note.getText()%></p>
                                        </div>
                                        <%  }
                                            } %>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div style="padding: 1.5rem 2rem; border-top: 1px solid var(--border-color); background-color: #f8fafc;">

                            <% if ("Pending".equals(status)) {%>
                            <div class="flex-row gap-2 justify-between align-center">
                                <span style="font-size: 0.85rem; color: #64748b; font-weight: 600;">Respond to Request</span>
                                <div class="flex-row gap-2">
                                    <form action="<%= request.getContextPath() %>/ProcessBooking" method="POST" style="margin: 0;">
                                        <input type="hidden" name="bookingId" value="<%= b.getBookingId()%>">
                                        <input type="hidden" name="action" value="decline">
                                        <button type="submit" class="btn text-sm font-bold" style="background-color: white; border: 1px solid #ef4444; color: #ef4444; padding: 0.6rem 1.2rem;">Decline</button>
                                    </form>
                                    <form action="<%= request.getContextPath() %>/ProcessBooking" method="POST" style="margin: 0;">
                                        <input type="hidden" name="bookingId" value="<%= b.getBookingId()%>">
                                        <input type="hidden" name="action" value="accept">
                                        <button type="submit" class="btn text-sm font-bold" style="background-color: var(--color-primary); color: white; padding: 0.6rem 1.2rem;">Accept Booking</button>
                                    </form>
                                </div>
                            </div>

                            <% } else if ("Confirmed".equals(status)) { %>
                            <div class="text-center text-sm text-muted font-bold" style="padding: 0.8rem; background: white; border-radius: 8px; border: 1px dashed #cbd5e1;">
                                <span class="material-symbols-outlined icon-sm" style="vertical-align: middle;">hourglass_empty</span> Waiting for Owner to drop off pet...
                            </div>

                            <% } else if ("Pending Handoff".equals(status)) {%>
                            <div class="flex-row justify-between align-center">
                                <span style="font-size: 0.85rem; color: #64748b; font-weight: 600;">Update Status</span>
                                <form action="<%= request.getContextPath() %>/Handshake" method="POST" style="margin: 0;">
                                    <input type="hidden" name="bookingId" value="<%= b.getBookingId()%>">
                                    <button type="submit" class="btn font-bold" style="background-color: var(--color-success); color: white; padding: 0.8rem 1.5rem; display: flex; align-items: center; gap: 8px;">
                                        <span class="material-symbols-outlined">pets</span> I Have Received The Pet
                                    </button>
                                </form>
                            </div>

                            <% } else if ("In Progress".equals(status)) {%>
                            <div class="flex-row justify-between align-center">
                                <span style="font-size: 0.85rem; color: #64748b; font-weight: 600;">Update Status</span>
                                <form action="<%= request.getContextPath() %>/Handshake" method="POST" style="margin: 0;">
                                    <input type="hidden" name="bookingId" value="<%= b.getBookingId()%>">
                                    <button type="submit" class="btn font-bold" style="background-color: #3b82f6; color: white; padding: 0.8rem 1.5rem; display: flex; align-items: center; gap: 8px;">
                                        <span class="material-symbols-outlined">task_alt</span> Complete Service
                                    </button>
                                </form>
                            </div>

                            <% } else if ("Completed".equals(status)) {
                                // 1. Fetch the Owner's Public Review for this specific booking
                                Review publicReview = careDAO.getReviewByBookingAndType(b.getBookingId(), "Public");

                                if (publicReview != null) {
                            %>
                            <div style="border: 1px solid var(--border-color); border-radius: 12px; background-color: white; padding: 1.5rem; margin-bottom: 1.5rem; box-shadow: 0 1px 3px rgba(0,0,0,0.02);">
                                <div class="flex-row justify-between align-center mb-3">
                                    <h4 class="font-bold text-sm text-muted" style="text-transform: uppercase; letter-spacing: 0.05em; margin-bottom: 10px;">Client Feedback</h4>
                                    <span class="text-xs text-muted"><%= publicReview.getCreatedAt().toString().substring(0, 10)%></span>
                                </div>

                                <div class="flex-row gap-1 mb-2" style="margin-bottom: 0">
                                    <% for (int star = 0; star < publicReview.getRating(); star++) { %>
                                    <span class="material-symbols-outlined" style="color: #f59e0b; font-size: 18px; font-variation-settings: 'FILL' 1;">star</span>
                                    <% } %>
                                    <% for (int emptyStar = publicReview.getRating(); emptyStar < 5; emptyStar++) { %>
                                    <span class="material-symbols-outlined" style="color: #cbd5e1; font-size: 18px;">star</span>
                                    <% }%>
                                </div>

                                <p class="text-sm" style="color: #334155; line-height: 1.6; font-style: italic; margin: 0;">"<%= publicReview.getText()%>"</p>
                            </div>
                            <%  } else { %>
                            <div class="text-sm text-muted italic mb-4" style="padding: 1rem; background: var(--bg-body); border-radius: 8px; border: 1px dashed var(--border-color);">
                                The owner has not left a public review for this booking yet.
                            </div>
                            <%  }

                                // 2. The Sitter's Private Notes (Your existing code)
                                if (!careDAO.hasReviewByType(b.getBookingId(), "Private")) {
                            %>
                            <div class="flex-col gap-2">
                                <span style="font-size: 0.85rem; color: #64748b; font-weight: 600;">Private Sitter Notes (Hidden from Owner)</span>
                                <form action="<%= request.getContextPath() %>/SubmitReview" method="POST" style="margin: 0; display: flex; flex-direction: column; gap: 0.5rem;">
                                    <input type="hidden" name="bookingId" value="<%= b.getBookingId()%>">
                                    <input type="hidden" name="listingId" value="0">
                                    <input type="hidden" name="type" value="Private">
                                    <input type="hidden" name="rating" value="5">
                                    <textarea name="text" class="form-control" rows="2" placeholder="Leave private behavior quirks for future sitters..." required style="resize: none; border-radius: 6px; padding: 0.5rem; width: 100%; border: 1px solid var(--border-color);"></textarea>
                                    <button type="submit" class="btn font-bold text-sm" style="background-color: #334155; color: white; padding: 0.6rem; border-radius: 6px; align-self: flex-end;">
                                        Save Note
                                    </button>
                                </form>
                            </div>
                            <%  } else { %>
                            <div class="text-center text-sm font-bold" style="color: var(--color-success);">
                                <span class="material-symbols-outlined icon-sm" style="vertical-align: middle;">verified</span> Service Completed & Notes Saved
                            </div>
                            <%  }
                            } else { %>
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
            // Master-Detail Toggling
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

            // Tab Filtering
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

            // Accordion Logic for Behavioral History
            function toggleHistory(bookingId) {
                const content = document.getElementById('history-content-' + bookingId);
                const arrow = document.getElementById('history-arrow-' + bookingId);

                if (content.style.display === 'none' || content.style.display === '') {
                    content.style.display = 'block';
                    arrow.style.transform = 'rotate(180deg)';
                } else {
                    content.style.display = 'none';
                    arrow.style.transform = 'rotate(0deg)';
                }
            }
        </script>
    </body>
</html>