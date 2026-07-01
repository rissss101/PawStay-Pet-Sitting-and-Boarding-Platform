package controller;

import dao.UserDAO;
import model.SitterApplication;
import model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet("/ManageApplications")
public class ManageApplicationsServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");

        // Security check: Only COORDINATOR can access this
        if (user == null || !"COORDINATOR".equals(user.getRole())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        UserDAO userDAO = new UserDAO();
        List<SitterApplication> pendingApps = userDAO.getPendingApplications();

        request.setAttribute("pendingApps", pendingApps);
        request.getRequestDispatcher("/CoordinatorApplications.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Handle Approve/Reject clicks
        int detailsId = Integer.parseInt(request.getParameter("detailsId"));
        int sitterId = Integer.parseInt(request.getParameter("sitterId"));
        String action = request.getParameter("action"); // "approve" or "reject"

        UserDAO userDAO = new UserDAO();
        boolean success = userDAO.processApplication(detailsId, sitterId, action);

        if (success) {
            response.sendRedirect(request.getContextPath() + "/ManageApplications?msg=processed");
        } else {
            response.sendRedirect(request.getContextPath() + "/ManageApplications?error=failed");
        }
    }
}
