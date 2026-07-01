package controller;

import dao.UserDAO;
import model.User;
import org.mindrot.jbcrypt.BCrypt; // IMPORT BCRYPT

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private UserDAO userDAO;

    public void init() {
        userDAO = new UserDAO();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirm_password"); 
        String role = request.getParameter("role");

        if (password == null || confirmPassword == null || !password.equals(confirmPassword)) {
            // APPLIED: request.getContextPath() for secure routing
            response.sendRedirect(request.getContextPath() + "/register.jsp?status=password_mismatch");
            return; 
        }

        if (role != null) {
            role = role.toUpperCase(); 
        }
        
        // NEW: Hash the password with a generated salt before passing it to the User model
        String hashedPassword = BCrypt.hashpw(password, BCrypt.gensalt(12));
        
        User newUser = new User(name, email, hashedPassword, role);

        boolean isRegistered = userDAO.registerUser(newUser);

        if (isRegistered) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?status=success");
        } else {
            response.sendRedirect(request.getContextPath() + "/register.jsp?status=error");
        }
    }
}