<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html class="light" lang="en">
    <head>
        <meta charset="utf-8"/>
        <meta content="width=device-width, initial-scale=1.0" name="viewport"/>
        <title>PawStay Login</title>
        <!-- Google Fonts -->
        <link href="https://fonts.googleapis.com" rel="preconnect"/>
        <link crossorigin="" href="https://fonts.gstatic.com" rel="preconnect"/>
        <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;700;800&amp;display=swap" rel="stylesheet"/>
        <link href="https://fonts.googleapis.com/css2?family=Noto+Sans:wght@400;500;700&amp;display=swap" rel="stylesheet"/>
        <!-- Material Symbols -->
        <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&amp;display=swap" rel="stylesheet"/>
        <!-- Tailwind CSS -->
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
                            "display": ["Plus Jakarta Sans", "Noto Sans", "sans-serif"]
                        },
                        borderRadius: {"DEFAULT": "0.25rem", "lg": "0.5rem", "xl": "0.75rem", "full": "9999px"},
                    },
                },
            }
        </script>
    </head>
    <body class="font-display bg-background-light dark:bg-background-dark text-[#111717] dark:text-white antialiased">
        <div class="flex min-h-screen w-full flex-row overflow-hidden">

            <!-- Left Pane: Image (Hidden on mobile, visible on large screens) -->
            <div class="hidden lg:flex lg:w-1/2 relative bg-gray-100 dark:bg-gray-800">
                <div class="absolute inset-0 w-full h-full bg-cover bg-center" data-alt="Happy golden retriever dog looking at camera in nature" style="background-image: url('https://plus.unsplash.com/premium_photo-1673967831980-1d377baaded2?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MXx8Y2F0c3xlbnwwfHwwfHx8MA%3D%3D');">
                    <!-- Overlay gradient for text readability -->
                    <div class="absolute inset-0 bg-gradient-to-t from-black/40 to-transparent"></div>
                </div>

                <!-- Branding/Quote on Image -->
                <div class="relative z-10 flex flex-col justify-end p-12 w-full text-white">
                    <a href="<%= request.getContextPath() %>/index.jsp" class="flex items-center gap-2 mb-4 hover:opacity-90 transition-opacity w-fit">
                        <span class="material-symbols-outlined text-4xl text-primary-300">pets</span>
                        <h2 class="text-3xl font-bold tracking-tight">PawStay</h2>
                    </a>
                    <p class="text-lg font-medium opacity-90 max-w-md">"The best care for your furry friends when you can't be there."</p>
                    <div class="flex items-center gap-2 mt-4">
                        <div class="flex text-yellow-400">
                            <span class="material-symbols-outlined text-xl" style="font-variation-settings: 'FILL' 1;">star</span>
                            <span class="material-symbols-outlined text-xl" style="font-variation-settings: 'FILL' 1;">star</span>
                            <span class="material-symbols-outlined text-xl" style="font-variation-settings: 'FILL' 1;">star</span>
                            <span class="material-symbols-outlined text-xl" style="font-variation-settings: 'FILL' 1;">star</span>
                            <span class="material-symbols-outlined text-xl" style="font-variation-settings: 'FILL' 1;">star</span>
                        </div>
                        <span class="text-sm font-semibold">Rated 5/5 by pet owners</span>
                    </div>
                </div>
            </div>

            <!-- Right Pane: Login Form -->
            <div class="flex w-full lg:w-1/2 flex-col justify-center items-center bg-white dark:bg-background-dark p-8 md:p-12 lg:p-24 transition-colors duration-200">
                <div class="w-full max-w-md space-y-8">

                    <!-- Mobile Logo (Visible only on small screens) -->
                    <div class="lg:hidden flex justify-center mb-6">
                        <a href="<%= request.getContextPath() %>/index.jsp" class="flex items-center gap-2 text-primary">
                            <span class="material-symbols-outlined text-4xl">pets</span>
                            <span class="text-2xl font-bold text-[#111717] dark:text-white">PawStay</span>
                        </a>
                    </div>

                    <!-- Header -->
                    <div class="flex flex-col gap-2 text-center lg:text-left">
                        <h1 class="text-[#111717] dark:text-white text-3xl md:text-4xl font-extrabold leading-tight tracking-tight">Welcome Back</h1>
                        <p class="text-[#648784] dark:text-gray-400 text-base font-normal">Please enter your details to sign in.</p>
                    </div>

                    <!-- Display Error Message if Login Fails -->
                    <%
                        String status = request.getParameter("status");
                        String reset = request.getParameter("reset");

                        if ("error".equals(status)) {
                    %>
                    <div class="p-4 mb-4 text-sm text-red-800 rounded-lg bg-red-50 dark:bg-gray-800 dark:text-red-400" role="alert">
                        <span class="font-medium">Login Failed!</span> Invalid email or password.
                    </div>
                    <%
                    } else if ("success".equals(status)) {
                    %>
                    <div class="p-4 mb-4 text-sm text-green-800 rounded-lg bg-green-50 dark:bg-gray-800 dark:text-green-400" role="alert">
                        <span class="font-medium">Success!</span> Account created. Please log in.
                    </div>
                    <%
                    } else if ("emailsent".equals(reset)) {
                    %>
                    <div class="p-4 mb-4 text-sm text-blue-800 rounded-lg bg-blue-50 dark:bg-gray-800 dark:text-blue-400" role="alert">
                        <span class="font-medium">Email Sent!</span> Please check your inbox (and spam folder) for the password reset link.
                    </div>
                    <%
                    } else if ("success".equals(reset)) {
                    %>
                    <div class="p-4 mb-4 text-sm text-green-800 rounded-lg bg-green-50 dark:bg-gray-800 dark:text-green-400" role="alert">
                        <span class="font-medium">Password Reset!</span> Your password has been successfully updated. You may now log in.
                    </div>
                    <%
                    } else if ("expired".equals(reset)) {
                    %>
                    <div class="p-4 mb-4 text-sm text-red-800 rounded-lg bg-red-50 dark:bg-gray-800 dark:text-red-400" role="alert">
                        <span class="font-medium">Link Expired!</span> Your reset link is invalid or has expired. Please request a new one.
                    </div>
                    <% }%>

                    <!-- Form -->
                    <form class="flex flex-col gap-5 mt-8" action="<%= request.getContextPath() %>/login" method="post">
                        <!-- Email Field -->
                        <div class="flex flex-col gap-2">
                            <label class="text-[#111717] dark:text-gray-200 text-sm font-medium leading-normal" for="email">Email Address</label>
                            <input class="form-input flex w-full min-w-0 flex-1 resize-none overflow-hidden rounded-lg text-[#111717] dark:text-white focus:outline-0 focus:ring-2 focus:ring-primary/50 border border-[#dce5e4] dark:border-gray-700 bg-white dark:bg-gray-900 focus:border-primary h-12 placeholder:text-[#648784] dark:placeholder:text-gray-500 px-4 text-base font-normal leading-normal transition-all" id="email" name="email" placeholder="name@example.com" type="email" required/>
                        </div>

                        <!-- Password Field -->
                        <div class="flex flex-col gap-2">
                            <label class="text-[#111717] dark:text-gray-200 text-sm font-medium leading-normal" for="password">Password</label>
                            <div class="relative flex w-full flex-1 items-stretch rounded-lg">
                                <input class="form-input flex w-full min-w-0 flex-1 resize-none overflow-hidden rounded-lg text-[#111717] dark:text-white focus:outline-0 focus:ring-2 focus:ring-primary/50 border border-[#dce5e4] dark:border-gray-700 bg-white dark:bg-gray-900 focus:border-primary h-12 placeholder:text-[#648784] dark:placeholder:text-gray-500 px-4 pr-12 text-base font-normal leading-normal transition-all" id="password" name="password" placeholder="••••••••" type="password" required/>
                                <button class="absolute right-0 top-0 bottom-0 px-3 flex items-center justify-center text-[#648784] dark:text-gray-400 hover:text-primary transition-colors focus:outline-none" type="button" onclick="togglePassword()">
                                    <span class="material-symbols-outlined" style="font-size: 20px;">visibility</span>
                                </button>
                            </div>
                        </div>

                        <!-- Forgot Password Link -->
                        <div class="flex justify-end">
                            <a class="text-primary hover:text-primary-hover dark:text-primary dark:hover:text-primary/80 text-sm font-medium leading-normal underline decoration-transparent hover:decoration-current transition-all" href="<%= request.getContextPath()%>/forgot_password.jsp">Forgot Password?</a>
                        </div>

                        <!-- Submit Button -->
                        <button type="submit" class="flex w-full items-center justify-center rounded-lg bg-primary h-12 px-5 text-white text-base font-bold leading-normal hover:bg-primary-hover active:scale-[0.98] transition-all shadow-sm hover:shadow-md">
                            Log In
                        </button>

                        <!-- Sign Up Link -->
                        <div class="flex justify-center gap-1 mt-2">
                            <p class="text-[#648784] dark:text-gray-400 text-sm font-normal">Don't have an account?</p>
                            <a class="text-primary hover:text-primary-hover font-bold text-sm hover:underline" href="register.jsp">Sign Up</a>
                        </div>
                    </form>
                </div>
            </div>
        </div>

        <!-- Password Toggle Script -->
        <script>
            function togglePassword() {
                var x = document.getElementById("password");
                if (x.type === "password") {
                    x.type = "text";
                } else {
                    x.type = "password";
                }
            }
        </script>
    </body>
</html>