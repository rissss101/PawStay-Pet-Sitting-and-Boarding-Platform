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

@WebServlet("/CheckoutServlet")
public class CheckoutServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        User owner = (User) session.getAttribute("user");

        // Security: Only logged-in Owners can checkout
        if (owner == null || !"OWNER".equals(owner.getRole())) {
            response.sendRedirect(request.getContextPath() + "login.jsp");
            return;
        }

        try {
            int bookingId = Integer.parseInt(request.getParameter("bookingId"));
            BookingDAO bookingDAO = new BookingDAO();
            Booking booking = bookingDAO.getBookingById(bookingId);

            if (booking != null && "Awaiting Payment".equals(booking.getStatus()) && booking.getOwnerId() == owner.getUserId()) {

                // Calculate the Commission Split (10% Platform, 90% Sitter)
                double total = booking.getTotalPrice();
                double platformFee = total * 0.10;
                double sitterPayout = total * 0.90;

                // Send data to the view
                request.setAttribute("booking", booking);
                request.setAttribute("platformFee", platformFee);
                request.setAttribute("sitterPayout", sitterPayout);

                request.getRequestDispatcher("/Payment.jsp").forward(request, response);
            } else {
                response.sendRedirect(request.getContextPath() + "BookingServlet?error=invalid_booking");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "BookingServlet?error=system_error");
        }
    }
}

