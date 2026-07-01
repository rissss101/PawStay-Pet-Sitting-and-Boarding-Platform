package controller;

import dao.UserDAO;
import model.User;
import java.io.IOException;
import java.net.URLEncoder;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private UserDAO userDAO;

    public void init() {
        userDAO = new UserDAO();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        User user = userDAO.loginUser(email, password);

        if (user != null) {
            HttpSession session = request.getSession();
            session.setAttribute("user", user);

            String role = user.getRole();
            String contextPath = request.getContextPath();

            // APPLIED: Secure routing & Session Persistence
            if ("OWNER".equalsIgnoreCase(role)) {

                // CHECK FOR PENDING SEARCH
                if (session.getAttribute("pendingSearch") != null) {

                    // Retrieve saved params
                    String location = (String) session.getAttribute("searchLocation");
                    String startDate = (String) session.getAttribute("searchStartDate");
                    String endDate = (String) session.getAttribute("searchEndDate");
                    String serviceType = (String) session.getAttribute("searchServiceType");

                    // Clean up session attributes
                    session.removeAttribute("pendingSearch");
                    session.removeAttribute("searchLocation");
                    session.removeAttribute("searchStartDate");
                    session.removeAttribute("searchEndDate");
                    session.removeAttribute("searchServiceType");

                    // Build Redirect URL with encoded query parameters
                    String queryStr = String.format("?location=%s&startDate=%s&endDate=%s&serviceType=%s",
                            URLEncoder.encode(location != null ? location : "", "UTF-8"),
                            URLEncoder.encode(startDate != null ? startDate : "", "UTF-8"),
                            URLEncoder.encode(endDate != null ? endDate : "", "UTF-8"),
                            URLEncoder.encode(serviceType != null ? serviceType : "", "UTF-8")
                    );

                    response.sendRedirect(request.getContextPath() + "/SearchListings" + queryStr);
                } else {
                    response.sendRedirect(request.getContextPath() + "/OwnerDashboard.jsp");
                }

            } else if ("SITTER".equalsIgnoreCase(role)) {
                response.sendRedirect(request.getContextPath() + "/SitterDashboard.jsp");
            } else if ("COORDINATOR".equalsIgnoreCase(role)) {
                response.sendRedirect(request.getContextPath() + "/AdminDashboard");
            } else {
                response.sendRedirect(request.getContextPath() + "/index.jsp");
            }
        } else {
            response.sendRedirect(request.getContextPath() + "/login.jsp?status=error");
        }
    }
}
