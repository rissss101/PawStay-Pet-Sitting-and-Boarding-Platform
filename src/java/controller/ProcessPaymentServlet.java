package controller;

import dao.BookingDAO;
import dao.NotificationDAO;
import dao.UserDAO; // Added UserDAO import
import model.Booking;
import model.User;
import dao.serviceListingDAO;
import model.serviceListing;
import dao.AddressDAO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.net.URLEncoder; // Added for Google Maps URL encoding

@WebServlet("/ProcessPaymentServlet")
public class ProcessPaymentServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        User owner = (User) session.getAttribute("user");

        if (owner == null || !"OWNER".equals(owner.getRole())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        try {
            int bookingId = Integer.parseInt(request.getParameter("bookingId"));

            BookingDAO bookingDAO = new BookingDAO();
            NotificationDAO notifDAO = new NotificationDAO();
            UserDAO userDAO = new UserDAO(); // Instantiate UserDAO
            Booking booking = bookingDAO.getBookingById(bookingId);

            if (booking != null) {
                boolean isPaid = bookingDAO.updateBookingStatus(bookingId, "Confirmed");

                if (isPaid) {
                    // Fetch Sitter ID. Assuming Booking model has getSitterId().
                    // If your architecture uses listingId, you may need: listingDAO.getListingById(booking.getListingId()).getSitterId();
                    // 1. Fetch the Listing to find out who the Sitter is
                    serviceListingDAO listingDAO = new serviceListingDAO();
                    int listingId = booking.getListingId();
                    serviceListing relatedListing = listingDAO.getListingById(listingId);

                    int sitterIdToNotify = relatedListing.getSitterId();

                    // 2. Now fetch the exact User object for that Sitter
                    User sitter = userDAO.getUserById(sitterIdToNotify);

                    notifDAO.addNotification(owner.getUserId(), "Payment successful for Booking #" + bookingId + "!");

                    // ---  EMAIL & MAPS CODE ---
                    try {
                        String ownerEmail = owner.getEmail();
                        String sitterEmail = sitter.getEmail(); // Dynamically fetched!

                        double total = booking.getTotalPrice();
                        double platformFee = total * 0.10;
                        double sitterPayout = total * 0.90;

                       
                        // 1. Instantiate the AddressDAO
                        AddressDAO addressDAO = new AddressDAO();

                        // 2. Fetch the perfectly formatted address strings
                        String ownerAddress = addressDAO.getFormattedAddressString(owner.getUserId());
                        String sitterAddress = addressDAO.getFormattedAddressString(sitter.getUserId());

                        String serviceType = booking.getServiceName();

                        // 3. Conditional Google Maps Routing Logic
                        String mapBaseUrl = "https://www.google.com/maps/search/?api=1&query=";
                        String ownerLocationHtml = "";
                        String sitterLocationHtml = "";

                        boolean isHouseSitting = serviceType != null && serviceType.equalsIgnoreCase("House Sitting");

                        if (isHouseSitting) {
                            // SCENARIO A: House Sitting (Sitter travels to Owner)

                            // Owner just gets a text confirmation
                            ownerLocationHtml = "<p style='margin-top: 20px;'><strong>Location:</strong> The sitter will come to your registered address.</p>";

                            // Sitter gets the Owner's Address & Map Link
                            String safeAddress = (ownerAddress != null && !ownerAddress.isEmpty()) ? ownerAddress : "Address not provided";
                            String mapLink = mapBaseUrl + URLEncoder.encode(safeAddress, "UTF-8");
                            sitterLocationHtml = "<h3 style='margin-top: 20px; color: #0d9488;'>Location Details:</h3>"
                                    + "<p>" + safeAddress + "</p><br>"
                                    + "<a href='" + mapLink + "' style='background-color: #0d9488; color: white; padding: 10px 20px; text-decoration: none; border-radius: 5px; display: inline-block;'>📍 Open in Google Maps</a>";
                        } else {
                            // SCENARIO B: Boarding, Daycare, Grooming, Walking (Owner travels to Sitter)

                            // Sitter just gets a text confirmation
                            sitterLocationHtml = "<p style='margin-top: 20px;'><strong>Location:</strong> The owner will bring their pet to your registered address.</p>";

                            // Owner gets the Sitter's Address & Map Link
                            String safeAddress = (sitterAddress != null && !sitterAddress.isEmpty()) ? sitterAddress : "Address not provided";
                            String mapLink = mapBaseUrl + URLEncoder.encode(safeAddress, "UTF-8");
                            ownerLocationHtml = "<h3 style='margin-top: 20px; color: #0d9488;'>Location Details:</h3>"
                                    + "<p>" + safeAddress + "</p><br>"
                                    + "<a href='" + mapLink + "' style='background-color: #0d9488; color: white; padding: 10px 20px; text-decoration: none; border-radius: 5px; display: inline-block;'>📍 Open in Google Maps</a>";
                        }

                        // 4. Format the Owner's HTML Receipt
                        String ownerSubject = "PawStay Receipt - Booking #" + bookingId;
                        String ownerHtmlMessage = "<div style='font-family: Arial, sans-serif; padding: 20px; border: 1px solid #ddd; max-width: 600px; margin: auto;'>"
                                + "<h2 style='color: #0d9488;'>PawStay Payment Receipt</h2>"
                                + "<p>Hi " + owner.getName() + ",</p>"
                                + "<p>Your payment was successful. Here are your booking details:</p>"
                                + "<table style='width: 100%; border-collapse: collapse; margin-top: 15px; text-align: left;'>"
                                + "<tr style='background-color: #f8fafc;'><td style='padding: 10px; border: 1px solid #ddd;'>Service:</td><td style='padding: 10px; border: 1px solid #ddd;'>" + serviceType + "</td></tr>"
                                + "<tr><td style='padding: 10px; border: 1px solid #ddd;'>Dates:</td><td style='padding: 10px; border: 1px solid #ddd;'>" + booking.getStartDate() + " to " + booking.getEndDate() + "</td></tr>"
                                + "<tr style='background-color: #f8fafc;'><td style='padding: 10px; border: 1px solid #ddd;'><strong>Total Paid:</strong></td><td style='padding: 10px; border: 1px solid #ddd;'><strong>RM " + String.format("%.2f", total) + "</strong></td></tr>"
                                + "</table>"
                                + ownerLocationHtml
                                + "<p style='margin-top: 30px; color: #666;'>Thank you for using PawStay!</p>"
                                + "</div>";

                        // 5. Format the Sitter's HTML Receipt (Now upgraded with a tidy table!)
                        String sitterSubject = "PawStay: Booking #" + bookingId + " Confirmed!";
                        String sitterHtmlMessage = "<div style='font-family: Arial, sans-serif; padding: 20px; border: 1px solid #ddd; max-width: 600px; margin: auto;'>"
                                + "<h2 style='color: #0d9488;'>You Have a Confirmed Booking!</h2>"
                                + "<p>Great news! The owner has completed the payment for Booking #" + bookingId + ".</p>"
                                + "<p>Please ensure you are ready for the check-in date. Here is the financial breakdown:</p>"
                                + "<table style='width: 100%; border-collapse: collapse; margin-top: 15px; text-align: left;'>"
                                + "<tr style='background-color: #f8fafc;'><td style='padding: 10px; border: 1px solid #ddd;'>Service:</td><td style='padding: 10px; border: 1px solid #ddd;'>" + serviceType + "</td></tr>"
                                + "<tr><td style='padding: 10px; border: 1px solid #ddd;'>Dates:</td><td style='padding: 10px; border: 1px solid #ddd;'>" + booking.getStartDate() + " to " + booking.getEndDate() + "</td></tr>"
                                + "<tr style='background-color: #f8fafc;'><td style='padding: 10px; border: 1px solid #ddd;'>Booking Total:</td><td style='padding: 10px; border: 1px solid #ddd;'>RM " + String.format("%.2f", total) + "</td></tr>"
                                + "<tr><td style='padding: 10px; border: 1px solid #ddd;'>Platform Fee (10%):</td><td style='padding: 10px; border: 1px solid #ddd; color: #ef4444;'>- RM " + String.format("%.2f", platformFee) + "</td></tr>"
                                + "<tr style='background-color: #ecfdf5;'><td style='padding: 10px; border: 1px solid #ddd; color: #047857;'><strong>Your Payout:</strong></td><td style='padding: 10px; border: 1px solid #ddd; color: #047857;'><strong>RM " + String.format("%.2f", sitterPayout) + "</strong></td></tr>"
                                + "</table>"
                                + sitterLocationHtml
                                + "</div>";

                        // 6. Send both emails
                        util.EmailUtility.sendHtmlEmail(ownerEmail, ownerSubject, ownerHtmlMessage);
                        util.EmailUtility.sendHtmlEmail(sitterEmail, sitterSubject, sitterHtmlMessage);

                    } catch (Exception ex) {
                        System.err.println("===== EMAIL SENDING FAILED =====");
                        ex.printStackTrace();
                    }
                    response.sendRedirect(request.getContextPath() + "/BookingServlet?msg=payment_successful");
                    return;
                } else {
                    response.sendRedirect(request.getContextPath() + "/BookingServlet?error=payment_failed");
                    return;
                }
            } else {
                response.sendRedirect(request.getContextPath() + "/BookingServlet?error=invalid");
                return;
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/BookingServlet?error=system_error");
            return;
        }
    }
}
