<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8"/>
    <meta content="width=device-width, initial-scale=1.0" name="viewport"/>
    <title>PawStay - Registration</title>
    <!-- Fonts & Icons -->
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;700;800&amp;family=Noto+Sans:wght@400;500;700&amp;display=swap" rel="stylesheet"/>
    <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&amp;display=swap" rel="stylesheet"/>
    <!-- Global CSS -->
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
</head>
<body>
    <div class="auth-split-layout">
        
        <!-- Left Side: Hero Image -->
        <div class="auth-pane-left">
            <div class="auth-overlay-text">
                <blockquote style="max-width: 32rem; margin-bottom: 2rem;">
                    <p style="font-size: 1.875rem; font-weight: 700; line-height: 1.25; margin-bottom: 1rem;">"Finding a sitter on PawStay was a lifesaver for my last trip. My dog was so happy!"</p>
                    <footer style="font-size: 1.125rem; font-weight: 500; opacity: 0.9;">— Sarah &amp; Buster</footer>
                </blockquote>
            </div>
            <img alt="Happy person running with a dog" class="auth-bg-image" src="https://lh3.googleusercontent.com/aida-public/AB6AXuAarw9JTV2DgOhFRf3fBOPKYaF2LecJJrznTBtc9uIhbE9BQrb-LT_wd3xcuIolnndg2O3YJlGfTOlb1RRg8FfCJpGejhHhlbBgD2G2mTaevGXMs_unbN_J_OYMeo1_rst6IIp0wkyPnODbrCEqyvie4Hf1F2gvDzFPXf_HX3gve8EhRxw9NEsCGX3ltEMtw_GDQqDZUjATTqj11qpSp0jSNCzimdNdBaXLZVai90XgIvLJ8cnKaUbf8-RQVPfPRx2tuThGlftc0x0"/>
        </div>

        <!-- Right Side: Registration Form -->
        <div class="auth-pane-right">
            
            <!-- Header -->
            <header class="auth-header">
                <!-- 1. CORRECTED LOGO -->
                <div class="flex-row gap-2">
                    <div class="nav-icon flex-row justify-center">
                        <span class="material-symbols-outlined">pets</span>
                    </div>
                    <a href="<%= request.getContextPath() %>/index.jsp" style="font-size: 1.25rem; font-weight: 800; color: var(--text-main);">PawStay</a>
                </div>
                
                <div style="font-size: 0.875rem; font-weight: 500; display: flex; align-items: center; gap: 0.5rem;">
                    <span class="text-muted hidden-mobile">Already a member? </span>
                    <!-- 2. CORRECTED LOGIN BUTTON DESIGN -->
                    <a href="<%= request.getContextPath() %>/login.jsp" class="btn btn-primary">Log In</a>
                </div>
            </header>

            <!-- Main Form Content -->
            <main class="auth-main-content">
                <div style="margin-bottom: 0.5rem;">
                    <h1 class="auth-page-title">Join PawStay</h1>
                    <p class="text-muted" style="font-size: 1rem;">Connect with trusted pet lovers in your area.</p>
                </div>

                <!-- 3. ERROR MESSAGE (Light Red Box on the "Yellow Line" area) -->
                <% 
                    String status = request.getParameter("status");
                    if ("error".equals(status)) {
                %>
                    <div class="alert-box-error" role="alert">
                        <span class="material-symbols-outlined icon-sm">error</span>
                        <div><strong>Registration Failed.</strong> This email might already be in use.</div>
                    </div>
                <% 
                    } else if ("password_mismatch".equals(status)) {
                %>
                    <div class="alert-box-error" role="alert">
                        <div><strong>Error:</strong> Passwords do not match. Please try again.</div>
                    </div>
                <% } %>

                <form class="flex-col gap-2" action="<%= request.getContextPath() %>/register" method="post" autocomplete="off">
                    
                    <!-- Role Toggle -->
                    <div class="role-switch-wrapper">
                        <label class="role-radio-label">
                            <input class="role-radio-input" name="role" type="radio" value="OWNER" checked/>
                            <div class="role-radio-button">
                                I want to Find a Sitter
                            </div>
                        </label>
                        <label class="role-radio-label">
                            <input class="role-radio-input" name="role" type="radio" value="SITTER"/>
                            <div class="role-radio-button">
                                I want to Be a Sitter
                            </div>
                        </label>
                    </div>

                    <!-- Full Name -->
                    <div class="form-group">
                        <label class="form-label" for="name">Full Name</label>
                        <div style="position: relative;">
                            <input class="form-control" id="name" name="name" placeholder="e.g. Jane Doe" type="text" required/>
                        </div>
                    </div>

                    <!-- Email Address -->
                    <div class="form-group">
                        <label class="form-label" for="email">Email Address</label>
                        <div style="position: relative;">
                            <input class="form-control" id="email" name="email" placeholder="name@example.com" type="email" required autocomplete="off"/>
                        </div>
                    </div>

                    <!-- Password Fields Grid -->
                    <div class="grid-2">
                        <div class="form-group">
                            <label class="form-label" for="password">Password</label>
                            <div style="position: relative;">
                                <input class="form-control" id="password" name="password" placeholder="8+ characters" type="password" required autocomplete="new-password"/>
                                <button type="button" class="btn-icon" style="position: absolute; right: 0.5rem; top: 50%; transform: translateY(-50%);" onclick="togglePassword('password')">
                                    <span class="material-symbols-outlined icon-sm">visibility</span>
                                </button>
                            </div>
                        </div>
                        <div class="form-group">
                            <label class="form-label">Confirm Password</label>
                            <div style="position: relative;">
                                <input class="form-control" id="confirm_password" name="confirm_password" placeholder="Repeat" type="password" required autocomplete="new-password"/>
                            </div>
                        </div>
                    </div>

                    <!-- Submit Button -->
                    <div style="padding-top: 0.5rem;">
                        <button type="submit" class="btn btn-primary btn-block btn-lg" style="box-shadow: var(--shadow-md);">
                            Create Account
                        </button>
                    </div>
                </form>

            </main>
        </div>
    </div>

    <!-- Password Toggle Logic -->
    <script>
        function togglePassword(id) {
            var x = document.getElementById(id);
            if (x.type === "password") {
                x.type = "text";
            } else {
                x.type = "password";
            }
        }
    </script>
</body>
</html>