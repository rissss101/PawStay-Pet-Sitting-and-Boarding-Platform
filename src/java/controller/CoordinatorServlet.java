package controller;

import dao.UserDAO;
import model.User;
import dao.serviceListingDAO; 
import model.serviceListing; // Needed to fetch the sitter's ID
import dao.NotificationDAO;  // NEW: Our Notification system

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/coordinator")
public class CoordinatorServlet extends HttpServlet {
    private UserDAO userDAO;
    private serviceListingDAO listingDAO;
    private NotificationDAO notificationDAO; 

    public void init() {
        userDAO = new UserDAO();
        listingDAO = new serviceListingDAO(); 
        notificationDAO = new NotificationDAO(); 
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        User admin = (User) session.getAttribute("user");
        
        // Security check
        if (admin == null || !"COORDINATOR".equals(admin.getRole())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String action = request.getParameter("action");
        
        // 1. Existing User Management Logic
        if ("toggleStatus".equals(action)) {
            int targetUserId = Integer.parseInt(request.getParameter("userId"));
            String currentStatus = request.getParameter("currentStatus");
            String newStatus = "ACTIVE".equals(currentStatus) ? "DISABLED" : "ACTIVE";
            
            userDAO.toggleUserStatus(targetUserId, newStatus);
            
            // FIXED: Redirect back to the new User Management router instead of the reporting dashboard
            response.sendRedirect(request.getContextPath() + "/ManageUsers");
        } 
        
        // 2. Approve Listing Logic with Notification
        else if ("approveListing".equals(action)) {
            int listingId = Integer.parseInt(request.getParameter("listingId"));
            
            listingDAO.updateListingStatus(listingId, "Approved");
            
            serviceListing listing = listingDAO.getListingById(listingId);
            if (listing != null) {
                String message = "Great news! Your service listing #" + listingId + " has been approved and is now live for pet owners to see.";
                notificationDAO.addNotification(listing.getSitterId(), message);
            }
            
            response.sendRedirect(request.getContextPath() + "/CoordinatorVerification.jsp");
        } 
        
        // 3. Reject Listing Logic with Notification
        else if ("rejectListing".equals(action)) {
            int listingId = Integer.parseInt(request.getParameter("listingId"));
            
            listingDAO.updateListingStatus(listingId, "Rejected");
            
            serviceListing listing = listingDAO.getListingById(listingId);
            if (listing != null) {
                String message = "Your service listing #" + listingId + " requires changes and was rejected. Please review your details and resubmit.";
                notificationDAO.addNotification(listing.getSitterId(), message);
            }
            
            response.sendRedirect(request.getContextPath() + "/CoordinatorVerification.jsp");
        }
    }
}