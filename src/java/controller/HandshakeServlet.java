package controller;

import dao.BookingDAO;
import model.Booking;
import model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/Handshake")
public class HandshakeServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("user");

        // 1. Security Check: Must be logged in
        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        try {
            int bookingId = Integer.parseInt(request.getParameter("bookingId"));
            String userRole = currentUser.getRole(); // "OWNER" or "SITTER"

            BookingDAO bookingDAO = new BookingDAO();

            // 2. Fetch the absolute truth from the database
            Booking booking = bookingDAO.getBookingById(bookingId);

            if (booking != null) {
                String currentStatus = booking.getStatus();

                // ==========================================================
                // 3. THE TIME GATEKEEPER (Prevents early Drop-Offs)
                // ==========================================================
                // Only block it if the booking is Confirmed and they are trying to Drop-Off
                if ("Confirmed".equalsIgnoreCase(currentStatus)) {
                    java.sql.Timestamp now = new java.sql.Timestamp(System.currentTimeMillis());

                    // If 'now' is BEFORE the official start date, block the handshake!
                    if (now.before(booking.getStartDate())) {

                        // Send them back to wherever they came from with an error flag
                        String referer = request.getHeader("Referer");
                        String redirectUrl = (referer != null && !referer.isEmpty()) ? referer : "dashboard.jsp";

                        // Safely append the error parameter
                        if (redirectUrl.contains("?")) {
                            response.sendRedirect(redirectUrl + "&error=too_early");
                        } else {
                            response.sendRedirect(redirectUrl + "?error=too_early");
                        }
                        return; // STOP execution here!
                    }
                }

                // ==========================================================
                // 4. Trigger the Strict State Machine
                // ==========================================================
                boolean isUpdated = bookingDAO.processDigitalHandshake(bookingId, currentStatus, userRole);

                if (isUpdated) {
                    // Success! Redirect back to wherever they clicked the button
                    String referer = request.getHeader("Referer");
                    if (referer != null && !referer.isEmpty()) {
                        // Append success message (cleanly handle existing URL parameters)
                        String successUrl = referer.contains("?") ? referer + "&msg=handshake_success" : referer + "?msg=handshake_success";
                        response.sendRedirect(successUrl);
                    } else {
                        response.sendRedirect(request.getContextPath() + "/dashboard.jsp?msg=handshake_success");
                    }
                    return;
                } else {
                    // This happens if someone tries to click a button out of order
                    String referer = request.getHeader("Referer");
                    String errUrl = (referer != null && !referer.isEmpty()) ? referer : "dashboard.jsp";
                    errUrl = errUrl.contains("?") ? errUrl + "&error=invalid_transition" : errUrl + "?error=invalid_transition";
                    response.sendRedirect(errUrl);
                    return;
                }
            } else {
                response.sendRedirect(request.getContextPath() + "/dashboard.jsp?error=not_found");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/dashboard.jsp?error=system_error");
        }
    }
}
