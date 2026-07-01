<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html class="light" lang="en">
<head>
    <meta charset="utf-8"/>
    <meta content="width=device-width, initial-scale=1.0" name="viewport"/>
    <title>Forgot Password - PawStay</title>
    <link href="https://fonts.googleapis.com" rel="preconnect"/>
    <link crossorigin="" href="https://fonts.gstatic.com" rel="preconnect"/>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;700;800&display=swap" rel="stylesheet"/>
    <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&display=swap" rel="stylesheet"/>
    <script src="https://cdn.tailwindcss.com?plugins=forms,container-queries"></script>
    <script id="tailwind-config">
        tailwind.config = {
            darkMode: "class",
            theme: {
                extend: {
                    colors: {
                        "primary": "#0f766d",
                        "primary-hover": "#0d665e",
                        "background-light": "#f6f8f8",
                        "background-dark": "#112120",
                    },
                    fontFamily: {
                        "display": ["Plus Jakarta Sans", "sans-serif"]
                    }
                }
            }
        }
    </script>
</head>
<body class="font-display bg-background-light dark:bg-background-dark text-[#111717] dark:text-white antialiased min-h-screen flex items-center justify-center p-4">
    
    <div class="w-full max-w-md bg-white dark:bg-gray-900 rounded-2xl shadow-xl p-8 border border-gray-100 dark:border-gray-800">
        
        <div class="flex justify-center mb-6">
            <a href="<%= request.getContextPath() %>/index.jsp" class="flex items-center gap-2 text-primary">
                <span class="material-symbols-outlined text-4xl">pets</span>
                <span class="text-2xl font-bold text-[#111717] dark:text-white">PawStay</span>
            </a>
        </div>

        <div class="text-center mb-8">
            <h1 class="text-2xl font-extrabold tracking-tight mb-2">Reset Password</h1>
            <p class="text-gray-500 dark:text-gray-400 text-sm">Enter your email address and we'll send you a link to reset your password.</p>
        </div>

        <% String error = request.getParameter("error");
           if ("invalidemail".equals(error)) { %>
            <div class="p-3 mb-4 text-sm text-red-800 rounded-lg bg-red-50 dark:bg-gray-800 dark:text-red-400">
                Email address not found.
            </div>
        <% } else if ("mailfailed".equals(error)) { %>
            <div class="p-3 mb-4 text-sm text-red-800 rounded-lg bg-red-50 dark:bg-gray-800 dark:text-red-400">
                Failed to send email. Please try again later.
            </div>
        <% } %>

        <form action="<%= request.getContextPath() %>/forgotPassword" method="POST" class="flex flex-col gap-5">
            <div class="flex flex-col gap-2">
                <label class="text-sm font-medium" for="email">Email Address</label>
                <input class="form-input w-full rounded-lg border-gray-300 dark:border-gray-700 bg-white dark:bg-gray-800 focus:border-primary focus:ring-primary/50 h-12 px-4 transition-all" id="email" name="email" placeholder="name@example.com" type="email" required/>
            </div>

            <button type="submit" class="w-full rounded-lg bg-primary h-12 px-5 text-white font-bold hover:bg-primary-hover active:scale-[0.98] transition-all shadow-md">
                Send Reset Link
            </button>

            <div class="text-center mt-4">
                <a href="<%= request.getContextPath() %>/login.jsp" class="text-primary hover:underline text-sm font-medium flex items-center justify-center gap-1">
                    <span class="material-symbols-outlined text-sm">arrow_back</span> Back to Login
                </a>
            </div>
        </form>
    </div>

</body>
</html>