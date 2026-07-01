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
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.List;

@WebServlet("/BookingServlet")
public class BookingServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        User owner = (User) session.getAttribute("user");

        // 1. Security Check
        if (owner == null || !"OWNER".equals(owner.getRole())) {
            response.sendRedirect(request.getContextPath() +"login.jsp");
            return;
        }

        try {
            // 2. Parse Form Data
            int listingId = Integer.parseInt(request.getParameter("listingId"));
            int sitterId = Integer.parseInt(request.getParameter("sitterId"));
            int petId = Integer.parseInt(request.getParameter("petId"));

            // NEW: Grab the specific service name the Owner selected
            String serviceName = request.getParameter("serviceName");

            // NEW: Parse datetime-local from the frontend (Format: "YYYY-MM-DDTHH:mm")
            // And convert it directly into SQL Timestamps for our Gatekeeper
            String startStr = request.getParameter("startDate");
            String endStr = request.getParameter("endDate");
            LocalDateTime startDateTime = LocalDateTime.parse(startStr);
            LocalDateTime endDateTime = LocalDateTime.parse(endStr);
            Timestamp startTimestamp = Timestamp.valueOf(startDateTime);
            Timestamp endTimestamp = Timestamp.valueOf(endDateTime);

            // 3. SECURE PRICE CALCULATION ENGINE
            dao.serviceListingDAO listingDao = new dao.serviceListingDAO();
            model.serviceListing listing = listingDao.getListingById(listingId);

            double totalPrice = 0.0;

            if ("House Sitting".equalsIgnoreCase(serviceName)) {
                // 1. Unpack their custom House Sitting rules
                org.json.JSONObject details = new org.json.JSONObject(listing.getServiceDetails());
                int minHours = details.optInt("minHours", 1); // Default to 1 if missing
                double extraRate = details.optDouble("extraHourlyRate", 0.0);

                // 2. Calculate total hours requested
                long totalHours = ChronoUnit.HOURS.between(startDateTime, endDateTime);
                if (totalHours < 1) {
                    totalHours = 1; // Minimum 1 hour charge
                }
                // 3. Apply the custom formula
                if (totalHours <= minHours) {
                    totalPrice = listing.getPricePerDay(); // Base Price covers it
                } else {
                    long extraHours = totalHours - minHours;
                    totalPrice = listing.getPricePerDay() + (extraHours * extraRate);
                }

            } else if ("Grooming".equalsIgnoreCase(serviceName) || "Dog Walking".equalsIgnoreCase(serviceName)) {
                // Hourly/Session Services: Flat base rate per session requested
                // (Since these are strictly 1-hour sessions per pet right now)
                totalPrice = listing.getPricePerDay();

            } else {
                // Boarding & Daycare: Daily Rate
                long days = Math.max(1, ChronoUnit.DAYS.between(startDateTime.toLocalDate(), endDateTime.toLocalDate()));
                totalPrice = days * listing.getPricePerDay();
            }

            // 4. THE GATEKEEPER CHECK (Overlap Matrix)
            BookingDAO bookingDAO = new BookingDAO();
            String availabilityCheck = bookingDAO.checkAvailability(listingId, petId, serviceName, startTimestamp, endTimestamp);

            // If it returns anything OTHER than "Available", the booking is blocked!
            if (!"Available".equals(availabilityCheck)) {
                // Store the exact error message and previous inputs in session to show the Owner
                session.setAttribute("bookingError", "Booking Failed: " + availabilityCheck);
                session.setAttribute("bookingPetId", String.valueOf(petId));
                session.setAttribute("bookingServiceName", serviceName);
                session.setAttribute("bookingStartDate", startStr);
                session.setAttribute("bookingEndDate", endStr);

                response.sendRedirect(request.getContextPath() + "/ViewProfile?id=" + listingId);
                return;
            }

            // 5. Create Booking
            Booking newBooking = new Booking();
            newBooking.setOwnerId(owner.getUserId());
            newBooking.setListingId(listingId);
            newBooking.setPetId(petId);
            newBooking.setServiceName(serviceName);     // NEW
            newBooking.setStartDate(startTimestamp);    // NEW (Timestamp)
            newBooking.setEndDate(endTimestamp);        // NEW (Timestamp)
            newBooking.setTotalPrice(totalPrice);

            Booking savedBooking = bookingDAO.createBooking(newBooking);

            if (savedBooking != null) {
                // 6. Notify the Sitter
                NotificationDAO notifDAO = new NotificationDAO();
                String message = "New " + serviceName + " Request! " + owner.getName() + " wants to book from " + startDateTime.toLocalDate() + " to " + endDateTime.toLocalDate() + ".";
                notifDAO.addNotification(sitterId, message);

                // Success! Redirect Owner to their "My Bookings" page
                response.sendRedirect(request.getContextPath() + "/OwnerDashboard.jsp?msg=booking_sent");
            } else {
                response.sendRedirect(request.getContextPath() + "/ViewProfile?id=" + listingId + "&error=db_fail");
            }

        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("bookingError", "System error: Please check your date formatting.");
            response.sendRedirect(request.getContextPath() + "/SearchListings");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        BookingDAO bookingDAO = new BookingDAO();

        if ("SITTER".equals(user.getRole())) {
            List<Booking> incomingBookings = bookingDAO.getBookingsForSitter(user.getUserId());
            request.setAttribute("bookings", incomingBookings);
            request.getRequestDispatcher("/SitterBookings.jsp").forward(request, response);

        } else if ("OWNER".equals(user.getRole())) {
            List<Booking> myBookings = bookingDAO.getBookingsForOwner(user.getUserId());
            request.setAttribute("bookings", myBookings);
            request.getRequestDispatcher("/OwnerBookings.jsp").forward(request, response);

        } else {
            response.sendRedirect(request.getContextPath() + "/index.jsp");
        }
    }
}
