package controller;

import dao.WalletDAO;
import model.User;
import util.EmailUtility; // Added for email support

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/WithdrawalServlet")
public class WithdrawalServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        User sitter = (User) session.getAttribute("user");

        // 1. Strict Security Check: Only logged-in Sitters can access this
        if (sitter == null || !"SITTER".equals(sitter.getRole())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        try {
            // 2. Grab the inputs from sitter_cashout.jsp
            String bankName = request.getParameter("bankName");
            String accountNumber = request.getParameter("accountNumber");
            double requestedAmount = Double.parseDouble(request.getParameter("amount"));

            // 3. Process the simulated instant cashout
            WalletDAO walletDAO = new WalletDAO();
            boolean isSuccess = walletDAO.processInstantCashout(sitter.getUserId(), requestedAmount, bankName, accountNumber);

            // 4. Route back to the UI and send the email
            if (isSuccess) {

                // --- EMAIL CONFIRMATION LOGIC ---
                try {
                    String sitterEmail = sitter.getEmail();
                    String emailSubject = "PawStay: Withdrawal Successful";

                    // Security Best Practice: Mask the account number to show only the last 4 digits
                    String maskedAccount = "**** **** **** " + accountNumber.substring(Math.max(0, accountNumber.length() - 4));

                    // Format the HTML Receipt to match your PawStay theme
                    String htmlMessage = "<div style='font-family: Arial, sans-serif; padding: 20px; border: 1px solid #ddd; max-width: 600px; margin: auto;'>"
                            + "<h2 style='color: #10b981;'>Withdrawal Processed Successfully!</h2>"
                            + "<p>Hi " + sitter.getName() + ",</p>"
                            + "<p>Your request to withdraw your PawStay earnings has been processed. The funds have been transferred to your designated bank account.</p>"
                            + "<table style='width: 100%; border-collapse: collapse; margin-top: 15px; text-align: left;'>"
                            + "<tr style='background-color: #f8fafc;'><td style='padding: 10px; border: 1px solid #ddd;'><strong>Transfer Amount:</strong></td><td style='padding: 10px; border: 1px solid #ddd; color: #10b981;'><strong>RM " + String.format("%.2f", requestedAmount) + "</strong></td></tr>"
                            + "<tr><td style='padding: 10px; border: 1px solid #ddd;'>Bank Name:</td><td style='padding: 10px; border: 1px solid #ddd;'>" + bankName + "</td></tr>"
                            + "<tr style='background-color: #f8fafc;'><td style='padding: 10px; border: 1px solid #ddd;'>Account Number:</td><td style='padding: 10px; border: 1px solid #ddd;'>" + maskedAccount + "</td></tr>"
                            + "<tr><td style='padding: 10px; border: 1px solid #ddd;'>Transaction Status:</td><td style='padding: 10px; border: 1px solid #ddd;'>Completed</td></tr>"
                            + "</table>"
                            + "<p style='margin-top: 30px; color: #666;'>Thank you for providing excellent pet care on PawStay!</p>"
                            + "</div>";

                    // Send the email in the background
                    EmailUtility.sendHtmlEmail(sitterEmail, emailSubject, htmlMessage);

                } catch (Exception emailEx) {
                    // If the SMTP server fails, we catch it here so the Sitter still gets their web success popup
                    System.err.println("===== WITHDRAWAL EMAIL FAILED TO SEND =====");
                    emailEx.printStackTrace();
                }
                // --------------------------------

                // Success! Send them back to the dashboard to see the green popup.
                response.sendRedirect(request.getContextPath() + "/SitterDashboard.jsp?msg=cashout_success");
            } else {
                response.sendRedirect(request.getContextPath() + "/sitter_cashout.jsp?error=insufficient_funds");
            }

        } catch (NumberFormatException e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/sitter_cashout.jsp?error=invalid_amount");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/sitter_cashout.jsp?error=system_error");
        }
    }
}
