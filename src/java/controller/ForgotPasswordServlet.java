package controller;

import dao.UserDAO;
import java.io.IOException;
import java.util.Properties;
import java.util.UUID;
import javax.mail.*;
import javax.mail.internet.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/forgotPassword")
public class ForgotPasswordServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String email = request.getParameter("email");
        UserDAO dao = new UserDAO();
        
        // 1. Generate a secure random token
        String token = UUID.randomUUID().toString();
        
        // 2. Save it to the database
        if (dao.createPasswordResetToken(email, token)) {
            
            // 3. Construct the secure reset link
            // e.g., http://localhost:8080/PawStay/reset_password.jsp?token=abc-123...
            String resetLink = request.getScheme() + "://" + request.getServerName() + ":" + request.getServerPort() 
                             + request.getContextPath() + "/reset_password.jsp?token=" + token;

            // 4. Setup JavaMail Configuration (Using Gmail SMTP)
            String senderEmail = "pawstay123@gmail.com"; 
            String senderPassword = "awcu uvlv yzet qrfr"; // Use a Gmail App Password!
            
            Properties props = new Properties();
            props.put("mail.smtp.auth", "true");
            props.put("mail.smtp.starttls.enable", "true");
            props.put("mail.smtp.host", "smtp.gmail.com");
            props.put("mail.smtp.port", "587");

            Session session = Session.getInstance(props, new javax.mail.Authenticator() {
                protected PasswordAuthentication getPasswordAuthentication() {
                    return new PasswordAuthentication(senderEmail, senderPassword);
                }
            });

            try {
                Message message = new MimeMessage(session);
                message.setFrom(new InternetAddress(senderEmail));
                message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(email));
                message.setSubject("PawStay - Password Reset Request");
                message.setText("Hello,\n\nYou requested a password reset. Click the link below to change your password. "
                              + "This link will expire in 15 minutes.\n\n" + resetLink);

                Transport.send(message);
                
                // Redirect back to login with a success message
                response.sendRedirect(request.getContextPath() + "/login.jsp?reset=emailsent");
                
            } catch (MessagingException e) {
                e.printStackTrace();
                response.sendRedirect(request.getContextPath() + "/forgot_password.jsp?error=mailfailed");
            }
        } else {
            response.sendRedirect(request.getContextPath() + "/forgot_password.jsp?error=invalidemail");
        }
    }
}