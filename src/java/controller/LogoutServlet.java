package controller;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.Cookie;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/LogoutServlet")
public class LogoutServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

   protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
            
        // 1. Get the current session, but don't create a new one if it doesn't exist (false)
        HttpSession session = request.getSession(false);
        
        // 2. If a session exists, destroy it completely
        if (session != null) {
            session.invalidate(); // This is the crucial line!
        }
        
        // 3. Optional but good practice: Clear any cookies related to the session
        Cookie[] cookies = request.getCookies();
        if (cookies != null) {
            for (Cookie cookie : cookies) {
                if (cookie.getName().equals("JSESSIONID")) {
                    cookie.setMaxAge(0);
                    cookie.setPath("/");
                    response.addCookie(cookie);
                    break;
                }
            }
        }

        // 4. Redirect the user back to the login page with a success message
        response.sendRedirect(request.getContextPath() + "/login.jsp?msg=logged_out");
    }
}