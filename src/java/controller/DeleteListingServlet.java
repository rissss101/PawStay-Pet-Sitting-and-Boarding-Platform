package controller;

import dao.serviceListingDAO;
import model.User;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet(name = "DeleteListingServlet", urlPatterns = {"/DeleteListingServlet"})
public class DeleteListingServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");

        // Security check
        if (user == null || !"SITTER".equals(user.getRole())) {
            response.sendRedirect(request.getContextPath() + "login.jsp");
            return;
        }

        String listingIdStr = request.getParameter("listingId");

        if (listingIdStr != null && !listingIdStr.isEmpty()) {
            int listingId = Integer.parseInt(listingIdStr);
            serviceListingDAO dao = new serviceListingDAO();
            
            // Execute the deletion
            boolean isDeleted = dao.deleteListing(listingId);

            if (isDeleted) {
                response.sendRedirect(request.getContextPath() + "ViewListings.jsp?msg=listing_deleted");
            } else {
                response.sendRedirect(request.getContextPath() + "EditListing.jsp?listingId=" + listingId + "&error=delete_failed");
            }
        } else {
            response.sendRedirect(request.getContextPath() + "ViewListings.jsp");
        }
    }
}