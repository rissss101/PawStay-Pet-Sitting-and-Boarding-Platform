package controller;

import dao.ReviewDAO;
import model.Review;
import model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/SubmitReview")
public class SubmitReviewServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        try {
            int bookingId = Integer.parseInt(request.getParameter("bookingId"));
            int listingId = Integer.parseInt(request.getParameter("listingId"));
            int rating = Integer.parseInt(request.getParameter("rating"));
            String text = request.getParameter("text");
            String type = request.getParameter("type"); // "Public" or "Private"

            dao.BookingDAO bDAO = new dao.BookingDAO();
            model.Booking targetBooking = bDAO.getBookingById(bookingId);
            int safeListingId = targetBooking.getListingId();
            
            ReviewDAO reviewDAO = new ReviewDAO();

            // Double check they haven't already submitted THIS type of review
            if (reviewDAO.hasReviewByType(bookingId, type)) {
                response.sendRedirect(request.getContextPath() + "/BookingServlet?error=already_reviewed");
                return;
            }

            Review review = new Review();
            review.setBookingId(bookingId);
            review.setListingId(safeListingId);
            review.setAuthorId(user.getUserId());
            review.setRating(rating);
            review.setText(text);
            review.setType(type);

            boolean isAdded = reviewDAO.addReview(review);

            if (isAdded) {
                response.sendRedirect(request.getContextPath() + "/BookingServlet?msg=review_submitted");
            } else {
                response.sendRedirect(request.getContextPath() + "/BookingServlet?error=review_failed");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/BookingServlet?error=system_error");
        }
    }
}
