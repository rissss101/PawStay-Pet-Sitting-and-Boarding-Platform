package controller;

import dao.UserDAO;
import org.mindrot.jbcrypt.BCrypt;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/resetPassword")
public class ResetPasswordServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String token = request.getParameter("token");
        String newPassword = request.getParameter("new_password");
        String confirmPassword = request.getParameter("confirm_password");

        // 1. Basic validation
        if (newPassword == null || !newPassword.equals(confirmPassword)) {
            response.sendRedirect(request.getContextPath() + "/reset_password.jsp?token=" + token + "&error=mismatch");
            return;
        }

        UserDAO dao = new UserDAO();
        
        // 2. Validate the token (Is it real? Has it expired?)
        String email = dao.validatePasswordResetToken(token);
        
        if (email != null) {
            // 3. Hash the new password!
            String hashedPw = BCrypt.hashpw(newPassword, BCrypt.gensalt(12));
            
            // 4. Update the DB and burn the token
            if (dao.updatePassword(email, hashedPw)) {
                dao.markTokenAsUsed(token);
                response.sendRedirect(request.getContextPath() + "/login.jsp?reset=success");
            } else {
                response.sendRedirect(request.getContextPath() + "/reset_password.jsp?token=" + token + "&error=dbfail");
            }
        } else {
            // Token was fake, already used, or older than 15 minutes
            response.sendRedirect(request.getContextPath() + "/login.jsp?reset=expired");
        }
    }
}