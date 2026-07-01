package controller;

import dao.AdminReportDAO;
import model.User;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.Map;

@WebServlet("/AdminDashboard")
public class AdminDashboardServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null || !"COORDINATOR".equals(user.getRole())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        AdminReportDAO reportDAO = new AdminReportDAO();
        
        // 1. Fetch Top-Level Metrics
        Map<String, Double> metrics = reportDAO.getPlatformMetrics();
        // 2. Fetch Chart Data
        Map<String, Integer> userRoles = reportDAO.getUserRoleDistribution();
        Map<String, Integer> serviceDist = reportDAO.getBookingServiceDistribution();
        
        request.setAttribute("metrics", metrics);
        request.setAttribute("userRoles", userRoles);
        request.setAttribute("serviceDist", serviceDist);
        
        request.getRequestDispatcher("/CoordinatorDashboard.jsp").forward(request, response);
    }
}