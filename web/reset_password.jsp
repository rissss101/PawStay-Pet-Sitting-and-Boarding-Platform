<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html class="light" lang="en">
    <head>
        <meta charset="utf-8"/>
        <meta content="width=device-width, initial-scale=1.0" name="viewport"/>
        <title>Create New Password - PawStay</title>
        <link href="https://fonts.googleapis.com" rel="preconnect"/>
        <link crossorigin="" href="https://fonts.gstatic.com" rel="preconnect"/>
        <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;700;800&display=swap" rel="stylesheet"/>
        <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&display=swap" rel="stylesheet"/>
        <script src="https://cdn.tailwindcss.com?plugins=forms"></script>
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
            function togglePassword(inputId) {
                var x = document.getElementById(inputId);
                if (x.type === "password") {
                    x.type = "text";
                } else {
                    x.type = "password";
                }
            }
        </script>
    </head>
    <body class="font-display bg-background-light dark:bg-background-dark text-[#111717] dark:text-white antialiased min-h-screen flex items-center justify-center p-4">

        <div class="w-full max-w-md bg-white dark:bg-gray-900 rounded-2xl shadow-xl p-8 border border-gray-100 dark:border-gray-800">

            <div class="text-center mb-8">
                <h1 class="text-2xl font-extrabold tracking-tight mb-2">Create New Password</h1>
                <p class="text-gray-500 dark:text-gray-400 text-sm">Your new password must be different from previously used passwords.</p>
            </div>

            <% String error = request.getParameter("error");
                if ("mismatch".equals(error)) { %>
            <div class="p-3 mb-4 text-sm text-red-800 rounded-lg bg-red-50 dark:bg-gray-800 dark:text-red-400">
                Passwords do not match. Please try again.
            </div>
            <% } else if ("dbfail".equals(error)) { %>
            <div class="p-3 mb-4 text-sm text-red-800 rounded-lg bg-red-50 dark:bg-gray-800 dark:text-red-400">
                System error. Could not update password.
            </div>
            <% }%>

            <form action="<%= request.getContextPath()%>/resetPassword" method="POST" class="flex flex-col gap-5">
                <input type="hidden" name="token" value="<%= request.getParameter("token")%>">

                <div class="flex flex-col gap-2">
                    <label class="text-sm font-medium" for="new_password">New Password</label>
                    <div class="relative flex w-full flex-1 items-stretch rounded-lg">
                        <input class="form-input flex w-full min-w-0 flex-1 resize-none overflow-hidden rounded-lg border-gray-300 dark:border-gray-700 bg-white dark:bg-gray-800 focus:border-primary focus:ring-primary/50 h-12 px-4 pr-12 transition-all" id="new_password" name="new_password" placeholder="••••••••" type="password" required minlength="8"/>
                        <button class="absolute right-0 top-0 bottom-0 px-3 flex items-center justify-center text-gray-500 hover:text-primary transition-colors focus:outline-none" type="button" onclick="togglePassword('new_password')">
                            <span class="material-symbols-outlined" style="font-size: 20px;">visibility</span>
                        </button>
                    </div>
                </div>

                <div class="flex flex-col gap-2">
                    <label class="text-sm font-medium" for="confirm_password">Confirm Password</label>
                    <div class="relative flex w-full flex-1 items-stretch rounded-lg">
                        <input class="form-input flex w-full min-w-0 flex-1 resize-none overflow-hidden rounded-lg border-gray-300 dark:border-gray-700 bg-white dark:bg-gray-800 focus:border-primary focus:ring-primary/50 h-12 px-4 pr-12 transition-all" id="confirm_password" name="confirm_password" placeholder="••••••••" type="password" required minlength="8"/>
                        <button class="absolute right-0 top-0 bottom-0 px-3 flex items-center justify-center text-gray-500 hover:text-primary transition-colors focus:outline-none" type="button" onclick="togglePassword('confirm_password')">
                            <span class="material-symbols-outlined" style="font-size: 20px;">visibility</span>
                        </button>
                    </div>
                </div>

                <button type="submit" class="w-full rounded-lg bg-primary h-12 px-5 text-white font-bold hover:bg-primary-hover active:scale-[0.98] transition-all shadow-md mt-2">
                    Reset Password
                </button>
            </form>
        </div>
    </body>
</html>