<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User" %>
<%@ page import="dao.UserDAO" %>
<%
    // 1. Authenticate the user is a SITTER
    User user = (User) session.getAttribute("user");
    if (user == null || !"SITTER".equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    // 2. Fetch the REAL Withdrawable Balance directly from the database
    UserDAO userDAO = new UserDAO();
    double availableBalance = userDAO.getWalletBalance(user.getUserId());
%>
<!DOCTYPE html>
<html class="light" lang="en">
    <head>
        <meta charset="utf-8"/>
        <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
        <title>Secure Cashout - PawStay</title>
        <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;700;800&display=swap" rel="stylesheet"/>
        <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&display=swap" rel="stylesheet"/>
        <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
    </head>
    <body style="background-color: #f8fafc; display: flex; flex-direction: column; min-height: 100vh;">

        <jsp:include page="navbar.jsp" />

        <main style="flex: 1; display: flex; justify-content: center; align-items: center; padding: 3rem 2rem;">
            <div style="max-width: 900px; width: 100%;">

                <div class="mb-2">
                    <h1 class="font-bold text-3xl" style="color: var(--color-primary);">Withdraw Funds</h1>
                </div>

                <div style="display: grid; grid-template-columns: 1fr 1.2fr; gap: 2rem;">

                    <div class="card card-padding" style="background: white; border-top: 5px solid var(--color-primary); box-shadow: 0 4px 6px -1px rgba(0,0,0,0.1); border-radius: 12px; height: fit-content;">
                        <h3 class="font-bold text-lg border-bottom pb-3 mb-3">Wallet Summary</h3>

                        <div class="flex-row justify-between mb-4 text-sm text-muted">
                            <span>Account Holder:</span>
                            <span class="font-bold text-main"><%= user.getName() %></span>
                        </div>

                        <div style="background-color: #f8fafc; padding: 1.5rem 1rem; border-radius: 8px; border: 1px solid #e2e8f0; text-align: center;">
                            <span class="text-sm block text-muted mb-1">Available Balance</span>
                            <span class="font-bold text-3xl block" style="color: var(--color-primary);">
                                RM <%= String.format("%.2f", availableBalance) %>
                            </span>
                        </div>

                        <div class="mt-4 text-xs text-muted" style="line-height: 1.5;">
                            <span class="material-symbols-outlined" style="font-size: 14px; vertical-align: middle; color: #10b981;">verified_user</span>
                            Funds are processed instantly and securely through our automated system.
                        </div>
                    </div>

                    <div class="card card-padding" style="background: white; box-shadow: 0 4px 6px -1px rgba(0,0,0,0.1); border-radius: 12px;">
                        <h3 class="font-bold text-lg mb-4">Transfer Details</h3>

                        <form action="<%= request.getContextPath() %>/WithdrawalServlet" method="POST" class="flex-col gap-4">
                            
                            <div class="form-group">
                                <label class="text-sm font-bold mb-1 block text-muted">Bank Name</label>
                                <select name="bankName" class="form-control" required style="width: 100%; padding: 0.85rem; border-radius: 8px; border: 1px solid #e2e8f0; background-color: #f8fafc; appearance: auto;">
                                    <option value="" disabled selected>Select your bank</option>
                                    <option value="Maybank">Maybank</option>
                                    <option value="CIMB Bank">CIMB Bank</option>
                                    <option value="Public Bank">Public Bank</option>
                                    <option value="RHB Bank">RHB Bank</option>
                                    <option value="Hong Leong Bank">Hong Leong Bank</option>
                                    <option value="Bank Islam">Bank Islam</option>
                                </select>
                            </div>

                            <div class="form-group">
                                <label class="text-sm font-bold mb-1 block text-muted">Account Number</label>
                                <input type="text" name="accountNumber" class="form-control" placeholder="e.g. 112233445566" pattern="\d{10,14}" title="10 to 14 digit account number" maxlength="14" required style="width: 100%; padding: 0.85rem; border-radius: 8px; border: 1px solid #e2e8f0; background-color: #f8fafc; font-family: monospace; font-size: 1.1rem;">
                            </div>

                            <div class="form-group">
                                <label class="text-sm font-bold mb-1 block text-muted">Amount to Withdraw (RM)</label>
                                <input type="number" name="amount" class="form-control" placeholder="0.00" step="0.01" min="1.00" max="<%= availableBalance %>" required style="width: 100%; padding: 0.85rem; border-radius: 8px; border: 1px solid #e2e8f0; background-color: #f8fafc; font-weight: bold;">
                            </div>

                            <% if (availableBalance > 0) { %>
                                <button type="submit" class="btn btn-block mt-4 font-bold" style="background-color: var(--color-primary); color: white; padding: 1.2rem; font-size: 1.1rem; border: none; border-radius: 8px; cursor: pointer;">
                                    <span class="material-symbols-outlined" style="vertical-align: middle; margin-right: 5px;">account_balance</span> Confirm Withdrawal
                                </button>
                            <% } else { %>
                                <button type="button" class="btn btn-block mt-4 font-bold" disabled style="background-color: #94a3b8; color: white; padding: 1.2rem; font-size: 1.1rem; border: none; border-radius: 8px; cursor: not-allowed;">
                                    Insufficient Funds
                                </button>
                            <% } %>

                        </form>
                    </div>

                </div>
            </div>
        </main>

        <jsp:include page="footer.jsp" />
    </body>
</html>