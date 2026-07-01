package controller;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/GuestSearchServlet")
public class GuestSearchServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();

        // 1. Stash the parameters into the session
        session.setAttribute("pendingSearch", true);
        session.setAttribute("searchLocation", request.getParameter("location"));
        session.setAttribute("searchStartDate", request.getParameter("startDate"));
        session.setAttribute("searchEndDate", request.getParameter("endDate"));
        session.setAttribute("searchServiceType", request.getParameter("serviceType"));

        // 2. Redirect to Login
        response.sendRedirect(request.getContextPath() + "/login.jsp?msg=Please login to view sitters");
    }
}
