package controller;

import dao.BookingDAO;
import dao.NotificationDAO;
import dao.WalletDAO; // NEW: Import the WalletDAO
import model.Booking;
import model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/CompleteBooking")
public class CompleteBookingServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");

        // Security check
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return; // Stops execution
        }

        try {
            int bookingId = Integer.parseInt(request.getParameter("bookingId"));
            BookingDAO bookingDAO = new BookingDAO();
            NotificationDAO notifDAO = new NotificationDAO();
            WalletDAO walletDAO = new WalletDAO(); // NEW: Initialize WalletDAO

            Booking booking = bookingDAO.getBookingById(bookingId);

            // CHANGED: Allow completion as long as it isn't ALREADY completed.
            // This allows Coordinators to resolve "Disputed" or "Overdue" bookings too!
            if (booking != null && !"Completed".equals(booking.getStatus())) {

                // CHANGED: Use the Escrow method to update status AND move money simultaneously
                boolean isUpdated = walletDAO.releaseEscrowFunds(bookingId, booking.getSitterId(), booking.getTotalPrice());

                if (isUpdated) {
                    // Send a notification back to the Owner
                    notifDAO.addNotification(booking.getOwnerId(), "Booking #" + bookingId + " has been marked as Completed. Thank you!");

                    // NEW: Notify the Sitter that they just got paid!
                    notifDAO.addNotification(booking.getSitterId(), "Booking #" + bookingId + " is Completed! The funds have been released to your digital wallet.");

                    if ("COORDINATOR".equals(user.getRole())) {
                        response.sendRedirect(request.getContextPath() + "/ManageDisputes?msg=booking_completed");
                    } else {
                        response.sendRedirect(request.getContextPath() + "/BookingServlet?msg=booking_completed");
                    }
                    return; // CRITICAL: Stops execution
                }
            } else {
                response.sendRedirect(request.getContextPath() + "/BookingServlet?error=invalid_status");
                return; // CRITICAL: Stops execution
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/BookingServlet?error=system_error");
            return; // CRITICAL: Stops execution
        }
    }
}
