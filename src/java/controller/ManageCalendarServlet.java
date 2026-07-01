package controller;

import dao.UserDAO;
import model.User;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/ManageCalendar")
public class ManageCalendarServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 1. Session Check
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null || !"SITTER".equals(user.getRole())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        UserDAO userDAO = new UserDAO();
        int userId = user.getUserId();

        // 2. Grab Action and Dates
        String action = request.getParameter("action");
        String selectedDate = request.getParameter("blockedDate"); // The new date
        String originalDate = request.getParameter("originalDate"); // The old date (used for update/remove)

        // 3. Process based on action
        try {
            if ("add".equals(action) && selectedDate != null && !selectedDate.isEmpty()) {
                userDAO.blockDate(userId, selectedDate);

            } else if ("update".equals(action) && selectedDate != null && originalDate != null) {
                // You will need to make sure this method exists in your UserDAO!
                userDAO.updateBlockedDate(userId, originalDate, selectedDate);

            } else if ("remove".equals(action)) {
                // The modal sends 'originalDate', but fallback to 'selectedDate' just in case
                String dateToRemove = (originalDate != null && !originalDate.isEmpty()) ? originalDate : selectedDate;
                if (dateToRemove != null && !dateToRemove.isEmpty()) {
                    userDAO.unblockDate(userId, dateToRemove);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        // 4. Smart Redirect: Send them back to exactly where they came from
        String referer = request.getHeader("Referer");
        if (referer != null && !referer.isEmpty()) {
            response.sendRedirect(referer);
        } else {
            response.sendRedirect(request.getContextPath() + "/viewListings.jsp");
        }
    }
}
