package controller;

import dao.BookingDAO;
import dao.NotificationDAO;
import model.Booking;
import model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/ProcessBooking")
public class ProcessBookingServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        User sitter = (User) session.getAttribute("user");

        // 1. Security Check: Only SITTERs can process bookings
        if (sitter == null || !"SITTER".equals(sitter.getRole())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        try {
            // 2. Get the data from the Accept/Decline form buttons
            int bookingId = Integer.parseInt(request.getParameter("bookingId"));
            String action = request.getParameter("action"); // e.g., "accept", "decline", "Reject"

            BookingDAO bookingDAO = new BookingDAO();
            NotificationDAO notifDAO = new NotificationDAO();

            // Fetch the booking so we know who the Owner is
            Booking booking = bookingDAO.getBookingById(bookingId);

            if (booking != null) {
                String newStatus = "";
                String notificationMessage = "";

                // 3. Determine the new status and the message to send the Owner
                if ("accept".equalsIgnoreCase(action) || "Approve".equalsIgnoreCase(action)) {
                    // MUST exactly match "Awaiting Payment" so the DAO triggers the 24-hour NOW() timer!
                    newStatus = "Awaiting Payment"; 
                    notificationMessage = "Great news! " + sitter.getName() + " has accepted your booking request for Booking #" + bookingId + ". Please proceed to payment within 24 hours to secure your spot.";
                } else if ("decline".equalsIgnoreCase(action) || "Reject".equalsIgnoreCase(action)) {
                    newStatus = "Rejected";
                    notificationMessage = "Unfortunately, " + sitter.getName() + " has declined your booking request for Booking #" + bookingId + ".";
                }

                // 4. Update Database (The new DAO method automatically handles the time stamping!)
                boolean isUpdated = bookingDAO.updateBookingStatus(bookingId, newStatus);

                // 5. Notify the Owner and Redirect
                if (isUpdated) {
                    // Send the notification
                    if (!notificationMessage.isEmpty()) {
                        notifDAO.addNotification(booking.getOwnerId(), notificationMessage);
                    }
                    
                    // Smart Redirect: Sends them right back to where they clicked the button
                    String referer = request.getHeader("Referer");
                    if (referer != null && !referer.isEmpty()) {
                        response.sendRedirect(referer);
                    } else {
                        response.sendRedirect(request.getContextPath() + "/BookingServlet?msg=processed");
                    }
                } else {
                    response.sendRedirect(request.getContextPath() + "/BookingServlet?error=update_failed");
                }
            } else {
                response.sendRedirect(request.getContextPath() + "/BookingServlet?error=not_found");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/BookingServlet?error=system_error");
        }
    }
}