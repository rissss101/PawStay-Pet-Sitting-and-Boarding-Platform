<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.ReviewDAO, model.Review, java.util.List" %>
<%
    // Fetch top 6 recent high-rated reviews
    ReviewDAO landingReviewDAO = new ReviewDAO();
    List<Review> landingReviews = landingReviewDAO.getTopReviews(5);
%>
<!DOCTYPE html>
<html class="light" lang="en">
    <head>
        <meta charset="utf-8"/>
        <meta content="width=device-width, initial-scale=1.0" name="viewport"/>
        <title>PawStay - Loving Pet Care</title>
        <!-- Google Fonts: Manrope -->
        <link href="https://fonts.googleapis.com" rel="preconnect"/>
        <link crossorigin="" href="https://fonts.gstatic.com" rel="preconnect"/>
        <link href="https://fonts.googleapis.com/css2?family=Manrope:wght@200..800&amp;display=swap" rel="stylesheet"/>
        <!-- Material Symbols -->
        <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&amp;display=swap" rel="stylesheet"/>
        <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&amp;display=swap" rel="stylesheet"/>
        <!-- Tailwind CSS -->
        <script src="https://cdn.tailwindcss.com?plugins=forms,container-queries"></script>
        <script id="tailwind-config">
            tailwind.config = {
                darkMode: "class",
                theme: {
                    extend: {
                        colors: {
                            "primary": "#0f756d",
                            "secondary": "#F97316", // Added based on user request for orange buttons
                            "background-light": "#f6f8f8",
                            "background-dark": "#112120",
                        },
                        fontFamily: {
                            "display": ["Manrope", "sans-serif"]
                        },
                        borderRadius: {"DEFAULT": "0.25rem", "lg": "0.5rem", "xl": "0.75rem", "full": "9999px"},
                    },
                },
            }
        </script>
        <style>
            /* Custom styles to ensure icons are vertically aligned */
            .material-symbols-outlined {
                vertical-align: middle;
            }

            /* Smooth scrolling */
            html {
                scroll-behavior: smooth;
            }
        </style>
    </head>
    <body class="font-display bg-background-light dark:bg-background-dark text-[#111717] dark:text-white overflow-x-hidden">
        <div class="relative flex h-auto min-h-screen w-full flex-col group/design-root">
            <!-- Top Navigation Bar -->
            <div class="w-full bg-white dark:bg-[#1a2e2d] border-b border-[#f0f4f4] dark:border-[#2a3e3d]">
                <div class="layout-container flex justify-center w-full">
                    <div class="flex flex-col w-full max-w-[1280px] px-4 md:px-10">
                        <header class="flex items-center justify-between whitespace-nowrap py-4">
                            <div class="flex items-center gap-2 text-primary">
                                <div class="size-8 flex items-center justify-center">
                                    <span class="material-symbols-outlined text-3xl">pets</span>
                                </div>
                                <h2 class="text-[#111717] dark:text-white text-xl font-bold leading-tight tracking-[-0.015em]">PawStay</h2>
                            </div>
                            <div class="flex items-center gap-4 md:gap-8">
                                <div class="hidden md:flex items-center gap-6">
                                    <a class="text-[#111717] dark:text-gray-200 text-sm font-medium hover:text-primary transition-colors" href="register.jsp">Become a Sitter</a>
                                    <a class="text-[#111717] dark:text-gray-200 text-sm font-medium hover:text-primary transition-colors" href="login.jsp">Login</a>
                                </div>
                                <!-- Changed button to anchor tag for navigation -->
                                <a href="register.jsp" class="flex min-w-[84px] cursor-pointer items-center justify-center overflow-hidden rounded-lg h-10 px-6 bg-[#F97316] hover:bg-[#ea660c] text-white text-sm font-bold leading-normal tracking-[0.015em] transition-colors shadow-sm decoration-0">
                                    <span class="truncate">Register</span>
                                </a>
                            </div>
                        </header>
                    </div>
                </div>
            </div>
            <!-- Hero Section -->
            <div class="w-full">
                <div class="layout-container flex justify-center w-full">
                    <div class="flex flex-col w-full max-w-[1280px] px-4 md:px-10 py-5">
                        <div class="@container">
                            <div class="@[480px]:p-0">
                                <div class="relative flex min-h-[560px] flex-col gap-6 bg-cover bg-center bg-no-repeat rounded-xl items-center justify-center px-4 pb-10 @[480px]:px-10 text-center overflow-hidden" data-alt="Happy golden retriever dog and a tabby cat sitting together on a rug in a sunny living room" style='background-image: linear-gradient(rgba(0, 0, 0, 0.2) 0%, rgba(0, 0, 0, 0.3) 100%), url("https://lh3.googleusercontent.com/aida-public/AB6AXuB9LEm8DFnfv0w3fuX40PcYf8L-aZuL6RWc38opxrpapQjT9pIYiSsT-SSwUhhoQvcHuUkFt_Yw04QPgxtA_Tgt4ANm6gg5SBUot9R-nop-ER89tfUyaUxU7LKa0MKMd9n2PvXZVE9eB5GJEUrbx_W4HJxYXL_Mficaw1IRNHxCI78rGDRS48CbciupcSaadNnmQ4QDWhRnZvf-2x6dH8nMFMjm6guFij7fAXWMcqJIUiqmxcdMTDBgjzZ_QoX7z9k0BClySGV8gJM");'>
                                    <div class="flex flex-col gap-4 max-w-[800px] z-10">
                                        <h1 class="text-white text-4xl font-black leading-tight tracking-[-0.033em] @[480px]:text-5xl md:text-6xl drop-shadow-md">
                                            Loving care for your pets when you're away.
                                        </h1>
                                        <h2 class="text-white text-lg font-medium leading-normal drop-shadow-sm max-w-[600px] mx-auto">
                                            Connect with verified local sitters for dog walking, house sitting, and drop-in visits.
                                        </h2>
                                    </div>
                                    <!-- Search Widget Form -->
                                    <form action="<%= request.getContextPath()%>/GuestSearchServlet" method="POST" class="bg-white p-4 rounded-xl shadow-xl flex flex-col md:flex-row gap-4 items-center">

                                        <!-- Location Input -->
                                        <div class="flex-1 w-full md:w-auto flex flex-col items-start gap-1">
                                            <label class="text-xs font-bold text-gray-500 uppercase tracking-wide ml-1">Location</label>
                                            <div class="relative w-full">
                                                <div class="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none text-primary">
                                                    <span class="material-symbols-outlined">location_on</span>
                                                </div>
                                                <!-- Added name="location" -->
                                                <input name="location" class="block w-full pl-10 pr-3 py-3 border border-gray-200 rounded-lg focus:ring-primary focus:border-primary text-sm text-gray-900 placeholder-gray-400 bg-gray-50" placeholder="City" type="text" value=""/>
                                            </div>
                                        </div>

                                        <!-- Dates Input (Split into Start and End for backend compatibility) -->
                                        <div class="flex-1 w-full md:w-auto flex flex-row gap-2">
                                            <div class="flex-1 flex flex-col items-start gap-1">
                                                <label class="text-xs font-bold text-gray-500 uppercase tracking-wide ml-1">Drop off</label>
                                                <div class="relative w-full">
                                                    <input name="startDate" type="date" class="block w-full px-2 py-3 border border-gray-200 rounded-lg focus:ring-primary focus:border-primary text-sm text-gray-900 bg-gray-50"/>
                                                </div>
                                            </div>
                                            <div class="flex-1 flex flex-col items-start gap-1">
                                                <label class="text-xs font-bold text-gray-500 uppercase tracking-wide ml-1">Pick up</label>
                                                <div class="relative w-full">
                                                    <input name="endDate" type="date" class="block w-full px-2 py-3 border border-gray-200 rounded-lg focus:ring-primary focus:border-primary text-sm text-gray-900 bg-gray-50"/>
                                                </div>
                                            </div>
                                        </div>

                                        <!-- Service Type Input -->
                                        <div class="flex-1 w-full md:w-auto flex flex-col items-start gap-1">
                                            <label class="text-xs font-bold text-gray-500 uppercase tracking-wide ml-1">Service</label>
                                            <div class="relative w-full">
                                                <div class="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none text-primary">
                                                    <span class="material-symbols-outlined">pets</span>
                                                </div>
                                                <!-- Added name="serviceType" and values to match your DB services -->
                                                <select name="serviceType" class="block w-full pl-10 pr-10 py-3 border border-gray-200 rounded-lg focus:ring-primary focus:border-primary text-sm text-gray-900 bg-gray-50 appearance-none">
                                                    <option value="All">All Services</option>
                                                    <option value="Boarding">Boarding</option>
                                                    <option value="House sitting">House sitting</option>
                                                    <option value="Pet DayCare">Pet DayCare</option>
                                                    <option value="Grooming">Grooming</option>
                                                    <option value="Dog Walking">Dog Walking</option>
                                                </select>
                                                <div class="absolute inset-y-0 right-0 pr-3 flex items-center pointer-events-none text-gray-400">
                                                    <span class="material-symbols-outlined text-sm">expand_more</span>
                                                </div>
                                            </div>
                                        </div>

                                        <!-- Search Button -->
                                        <div class="w-full md:w-auto flex flex-col justify-end h-full mt-auto pt-5 md:pt-0">
                                            <!-- Changed <a> to <button type="submit"> -->
                                            <button type="submit" class="w-full md:w-auto h-[46px] px-8 bg-primary hover:bg-[#0b5c55] text-white text-base font-bold rounded-lg shadow-lg transition-colors flex items-center justify-center gap-2">
                                                <span class="material-symbols-outlined text-[20px]">search</span>
                                                <span>Search</span>
                                            </button>
                                        </div>
                                    </form>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
            <!-- Features Section -->
            <div class="w-full py-16 bg-white dark:bg-[#1a2e2d]">
                <div class="layout-container flex justify-center w-full">
                    <div class="flex flex-col w-full max-w-[1080px] px-4 md:px-10">
                        <div class="flex flex-col items-center gap-12">
                            <h2 class="text-[#111717] dark:text-white text-3xl md:text-4xl font-bold leading-tight text-center max-w-[720px]">
                                Trust &amp; Safety First
                            </h2>
                            <div class="grid grid-cols-1 md:grid-cols-3 gap-8 w-full">
                                <!-- Feature 1 -->
                                <div class="flex flex-col items-center text-center p-6 rounded-xl border border-[#dce5e4] dark:border-[#2a3e3d] bg-background-light dark:bg-[#203433] shadow-sm hover:shadow-md transition-shadow">
                                    <div class="mb-4 size-16 rounded-full bg-primary/10 flex items-center justify-center text-primary">
                                        <span class="material-symbols-outlined text-4xl">verified_user</span>
                                    </div>
                                    <h3 class="text-[#111717] dark:text-white text-xl font-bold mb-2">Verified Sitters</h3>
                                    <p class="text-[#648784] dark:text-gray-300 text-sm leading-relaxed">
                                        Every sitter passes a comprehensive background check and identity verification.
                                    </p>
                                </div>
                                <!-- Feature 2 -->
                                <div class="flex flex-col items-center text-center p-6 rounded-xl border border-[#dce5e4] dark:border-[#2a3e3d] bg-background-light dark:bg-[#203433] shadow-sm hover:shadow-md transition-shadow">
                                    <div class="mb-4 size-16 rounded-full bg-primary/10 flex items-center justify-center text-primary">
                                        <span class="material-symbols-outlined text-4xl">lock</span>
                                    </div>
                                    <h3 class="text-[#111717] dark:text-white text-xl font-bold mb-2">Secure Booking</h3>
                                    <p class="text-[#648784] dark:text-gray-300 text-sm leading-relaxed">
                                        Cashless payments and reservation protection for every booking you make.
                                    </p>
                                </div>
                                <!-- Feature 3 -->
                                <div class="flex flex-col items-center text-center p-6 rounded-xl border border-[#dce5e4] dark:border-[#2a3e3d] bg-background-light dark:bg-[#203433] shadow-sm hover:shadow-md transition-shadow">
                                    <div class="mb-4 size-16 rounded-full bg-primary/10 flex items-center justify-center text-primary">
                                        <span class="material-symbols-outlined text-4xl">favorite</span>
                                    </div>
                                    <h3 class="text-[#111717] dark:text-white text-xl font-bold mb-2">Happiness Guarantee</h3>
                                    <p class="text-[#648784] dark:text-gray-300 text-sm leading-relaxed">
                                        24/7 support and veterinary coverage included for peace of mind while you're away.
                                    </p>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
            <!--Testimonials / Carousel--> 
            <div class="w-full py-16">
                <div class="layout-container flex justify-center w-full">
                    <div class="flex flex-col w-full max-w-[1230px] px-4 md:px-10">
                        <div class="flex flex-col gap-8">

                            <div class="flex items-center justify-between px-4">
                                <h2 class="text-[#111717] dark:text-white text-2xl font-bold">What pet parents are saying</h2>
                                <div class="flex gap-2">
                                    <button onclick="document.getElementById('reviews-carousel').scrollBy({left: -350, behavior: 'smooth'})" class="size-10 rounded-full border border-gray-200 flex items-center justify-center hover:bg-gray-100 dark:hover:bg-gray-800 dark:border-gray-700">
                                        <span class="material-symbols-outlined">arrow_back</span>
                                    </button>
                                    <button onclick="document.getElementById('reviews-carousel').scrollBy({left: 350, behavior: 'smooth'})" class="size-10 rounded-full border border-gray-200 flex items-center justify-center hover:bg-gray-100 dark:hover:bg-gray-800 dark:border-gray-700">
                                        <span class="material-symbols-outlined">arrow_forward</span>
                                    </button>
                                </div>
                            </div>

                            <div id="reviews-carousel" class="flex overflow-x-auto pb-6 gap-6 px-4 snap-x no-scrollbar">

                                <% if (landingReviews != null && !landingReviews.isEmpty()) {
                                        for (Review r : landingReviews) {
                                            String authorImg = r.getAuthorImage();
                                            String userImg;

                                            if (authorImg != null && !authorImg.trim().isEmpty()) {
                                                // We route the request through our new ImageServlet!
                                                userImg = request.getContextPath() + "/images/" + authorImg;
                                            } else {
                                                // Fallback default image
                                                userImg = request.getContextPath() + "/assets/default-avatar.png";
                                            }
                                %>

                                <div class="min-w-[300px] md:min-w-[360px] flex flex-col p-6 rounded-xl bg-white dark:bg-[#1a2e2d] border border-[#f0f4f4] dark:border-[#2a3e3d] shadow-sm snap-start">
                                    <div class="flex items-center gap-4 mb-4">
                                        <div class="size-12 rounded-full bg-gray-200 bg-cover bg-center" style="background-image: url('<%= userImg%>'); flex-shrink: 0;"></div>

                                        <div>
                                            <p class="font-bold text-[#111717] dark:text-white"><%= r.getAuthorName()%></p>

                                            <div class="flex text-yellow-400 text-sm">
                                                <% for (int i = 1; i <= 5; i++) {
                                                        if (i <= r.getRating()) { %>
                                                <span class="material-symbols-outlined text-sm fill-current">star</span>
                                                <% } else { %>
                                                <span class="material-symbols-outlined text-sm text-gray-300">star</span>
                                                <% }
                                                    }%>
                                            </div>
                                        </div>
                                    </div>

                                    <p class="text-[#111717] dark:text-gray-200 italic mb-4 line-clamp-3">"<%= r.getText()%>"</p>
                                    <span class="text-xs font-bold text-gray-400 uppercase tracking-wider mt-auto"><%= r.getServiceName()%></span>
                                </div>

                                <%  }
                                } else { %>
                                <div class="p-6 text-gray-500 italic">No reviews available yet.</div>
                                <% }%>

                            </div>

                        </div>
                    </div>
                </div>
            </div>
            <!-- Footer -->
            <footer class="w-full bg-primary text-white py-12">
                <div class="layout-container flex justify-center w-full">
                    <div class="flex flex-col w-full max-w-[1280px] px-4 md:px-10">
                        <div class="flex flex-col md:flex-row justify-between items-center md:items-start gap-8">
                            <div class="flex flex-col items-center md:items-start gap-4">
                                <div class="flex items-center gap-2">
                                    <span class="material-symbols-outlined text-3xl">pets</span>
                                    <h2 class="text-xl font-bold">PawStay</h2>
                                </div>
                                <p class="text-white/80 text-sm max-w-xs text-center md:text-left">
                                    Connecting pet owners with loving, verified sitters in your neighborhood.
                                </p>
                            </div>
                            <div class="flex flex-wrap justify-center gap-8 md:gap-16">
                                <div class="flex flex-col gap-3 text-center md:text-left">
                                    <h4 class="font-bold text-white text-base">Company</h4>
                                    <a class="text-white/80 hover:text-white text-sm" href="#">About Us</a>
                                    <a class="text-white/80 hover:text-white text-sm" href="#">Careers</a>
                                    <a class="text-white/80 hover:text-white text-sm" href="#">Blog</a>
                                </div>
                                <div class="flex flex-col gap-3 text-center md:text-left">
                                    <h4 class="font-bold text-white text-base">Support</h4>
                                    <a class="text-white/80 hover:text-white text-sm" href="#">Trust &amp; Safety</a>
                                    <a class="text-white/80 hover:text-white text-sm" href="#">Help Center</a>
                                    <a class="text-white/80 hover:text-white text-sm" href="#">Contact</a>
                                </div>
                            </div>
                            <div class="flex gap-4">
                                <!-- Social Icons (SVGs for Brands) -->
                                <a class="bg-white/10 hover:bg-white/20 p-2 rounded-full transition-colors text-white" href="#">
                                    <svg aria-hidden="true" class="w-5 h-5 fill-current" viewbox="0 0 24 24"><path d="M8.29 20.251c7.547 0 11.675-6.253 11.675-11.675 0-.178 0-.355-.012-.53A8.348 8.348 0 0022 5.92a8.19 8.19 0 01-2.357.646 4.118 4.118 0 001.804-2.27 8.224 8.224 0 01-2.605.996 4.107 4.107 0 00-6.993 3.743 11.65 11.65 0 01-8.457-4.287 4.106 4.106 0 001.27 5.477A4.072 4.072 0 012.8 9.713v.052a4.105 4.105 0 003.292 4.022 4.095 4.095 0 01-1.853.07 4.108 4.108 0 003.834 2.85A8.233 8.233 0 012 18.407a11.616 11.616 0 006.29 1.84"></path></svg>
                                </a>
                                <a class="bg-white/10 hover:bg-white/20 p-2 rounded-full transition-colors text-white" href="#">
                                    <svg aria-hidden="true" class="w-5 h-5 fill-current" viewbox="0 0 24 24"><path clip-rule="evenodd" d="M12.315 2c2.43 0 2.784.013 3.808.06 1.064.049 1.791.218 2.427.465a4.902 4.902 0 011.772 1.153 4.902 4.902 0 011.153 1.772c.247.636.416 1.363.465 2.427.048 1.067.06 1.407.06 4.123v.08c0 2.643-.012 2.987-.06 4.043-.049 1.064-.218 1.791-.465 2.427a4.902 4.902 0 01-1.153 1.772 4.902 4.902 0 01-1.772 1.153c-.636.247-1.363.416-2.427.465-1.067.048-1.407.06-4.123.06h-.08c-2.643 0-2.987-.012-4.043-.06-1.064-.049-1.791-.218-2.427-.465a4.902 4.902 0 01-1.772-1.153 4.902 4.902 0 01-1.153-1.772c-.247-.636-.416-1.363-.465-2.427-.047-1.024-.06-1.379-.06-3.808v-.63c0-2.43.013-2.784.06-3.808.049-1.064.218-1.791.465-2.427a4.902 4.902 0 011.153-1.772 4.902 4.902 0 011.772-1.153c.636-.247 1.363-.416 2.427-.465.957-.043 1.318-.06 3.857-.06h.486c.969 0 1.371.012 2.427.06h.001zm-3 3.375c-2.38 0-4.316 1.938-4.316 4.316 0 2.38 1.936 4.316 4.316 4.316 2.38 0 4.316-1.936 4.316-4.316 0-2.378-1.936-4.316-4.316-4.316zm0 6.471c-1.19 0-2.155-.964-2.155-2.155 0-1.19.965-2.155 2.155-2.155 1.19 0 2.155.965 2.155 2.155 0 1.19-.965 2.155-2.155 2.155zm5.853-5.92a1.44 1.44 0 100 2.88 1.44 1.44 0 000-2.88z" fill-rule="evenodd"></path></svg>
                                </a>
                                <a class="bg-white/10 hover:bg-white/20 p-2 rounded-full transition-colors text-white" href="#">
                                    <svg aria-hidden="true" class="w-5 h-5 fill-current" viewbox="0 0 24 24"><path clip-rule="evenodd" d="M22 12c0-5.523-4.477-10-10-10S2 6.477 2 12c0 4.991 3.657 9.128 8.438 9.878v-6.987h-2.54V12h2.54V9.797c0-2.506 1.492-3.89 3.777-3.89 1.094 0 2.238.195 2.238.195v2.46h-1.26c-1.243 0-1.63.771-1.63 1.562V12h2.773l-.443 2.89h-2.33v6.988C18.343 21.128 22 16.991 22 12z" fill-rule="evenodd"></path></svg>
                                </a>
                            </div>
                        </div>
                        <div class="mt-12 pt-8 border-t border-white/20 text-center">
                            <p class="text-white/60 text-sm">© 2024 PawStay. All rights reserved.</p>
                        </div>
                    </div>
                </div>
            </footer>
        </div>
    </body>
</html>