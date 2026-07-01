package controller;

import dao.serviceListingDAO;
import model.serviceListing;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import javax.servlet.http.HttpSession;
import model.User;

@WebServlet("/ViewProfile")
public class ViewProfileServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String action = request.getParameter("action");
        String idParam = request.getParameter("id");

        if ("portfolio".equals(action)) {
            // 1. Leave a "sticky note" in the Session memory instead of the URL
            HttpSession session = request.getSession();
            session.setAttribute("portfolioSitterId", idParam);
            session.setAttribute("viewMode", "portfolio"); 
            
            // 2. Redirect to the PURE, CLEAN URL
            response.sendRedirect(request.getContextPath() + "/ViewProfile"); 
        } else {
            doGet(request, response);
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        String idParam = request.getParameter("id");
        String viewMode = "normal"; // Default mode

        // 3. LOGIC CHECK: Are we loading a normal profile, or the clean portfolio?
        if (idParam != null && !idParam.isEmpty()) {
            // If the URL has an ID (e.g. ViewProfile?id=5), it's a normal visit. 
            // Clear the sticky notes so we don't accidentally load the portfolio.
            session.removeAttribute("viewMode");
            session.removeAttribute("portfolioSitterId");
        } else {
            // If the URL is totally clean (ViewProfile), check if we left a sticky note!
            String sessionMode = (String) session.getAttribute("viewMode");
            if ("portfolio".equals(sessionMode)) {
                idParam = (String) session.getAttribute("portfolioSitterId");
                viewMode = "portfolio";
            }
        }

        // 4. If we STILL have no ID, send them away.
        if (idParam == null || idParam.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/SearchListings"); 
            return;
        }

        try {
            int listingId = Integer.parseInt(idParam);
            serviceListingDAO dao = new serviceListingDAO();
            serviceListing profile = dao.getListingById(listingId);
            
            if (profile != null) {
                request.setAttribute("profile", profile);
                
                // Fetch the logged-in Owner's pets for the booking form
                User loggedInUser = (User) session.getAttribute("user");
                if (loggedInUser != null && "OWNER".equals(loggedInUser.getRole())) {
                    dao.PetDAO petDAO = new dao.PetDAO();
                    request.setAttribute("myPets", petDAO.getPetsByOwner(loggedInUser.getUserId()));
                }

                // ==========================================================
                // THE TRAFFIC COP (Reads the mode and directs traffic)
                // ==========================================================
                if ("portfolio".equals(viewMode)) {
                    request.getRequestDispatcher("/SitterPortfolio.jsp").forward(request, response);
                } else {
                    request.getRequestDispatcher("/sitterProfile.jsp").forward(request, response);
                }
                
            } else {
                response.sendRedirect(request.getContextPath() + "/SearchListings"); 
            }
            
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/SearchListings"); 
        }
    }
}