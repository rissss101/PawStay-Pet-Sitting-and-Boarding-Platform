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
import java.util.List;

@WebServlet("/ManageDisputes")
public class ManageDisputesServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null || !"COORDINATOR".equals(user.getRole())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        BookingDAO bookingDAO = new BookingDAO();
        List<Booking> stuckBookings = bookingDAO.getStuckBookings();

        request.setAttribute("stuckBookings", stuckBookings);
        request.getRequestDispatcher("/CoordinatorDisputes.jsp").forward(request, response);
    }
}
