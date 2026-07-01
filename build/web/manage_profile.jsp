<%@page import="model.SitterPublicProfile"%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User,model.Address, dao.AddressDAO" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    // ==========================================
    // FETCH EXISTING DATA FOR FORMS
    // ==========================================
    // 1. Fetch Address
    AddressDAO addrDAO = new AddressDAO();
    Address addr = addrDAO.getAddressByUserId(user.getUserId());

    // Clean retrieval directly from the Address object!
    String unitNo = (addr != null && addr.getUnitNo() != null) ? addr.getUnitNo() : "";
    String street = (addr != null && addr.getStreet() != null) ? addr.getStreet() : "";
    String city = (addr != null && addr.getCity() != null) ? addr.getCity() : "";
    String state = (addr != null && addr.getState() != null) ? addr.getState() : "";
    String zip = (addr != null && addr.getZipCode() != null) ? addr.getZipCode() : "";
    String phone = (user.getPhoneNumber() != null) ? user.getPhoneNumber() : "";

    // 2. Fetch Sitter Specific Settings
    String acceptedPets = "Both";
    int maxHome = 1;
    int maxWalk = 1;
    String bio = "";
    String savedSkills = "";
    String rawGallery = "";

    if ("SITTER".equals(user.getRole())) {
        try (java.sql.Connection conn = util.DBConnection.getConnection()) {

            String sqlDetails = "SELECT acceptedPets, maxHomeCapacity, maxWalkingCapacity FROM sitter_details WHERE sitterId = ?";
            try (java.sql.PreparedStatement pstmt = conn.prepareStatement(sqlDetails)) {
                pstmt.setInt(1, user.getUserId());
                try (java.sql.ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        acceptedPets = rs.getString("acceptedPets");
                        maxHome = rs.getInt("maxHomeCapacity");
                        maxWalk = rs.getInt("maxWalkingCapacity");
                    }
                }
            }

            String sqlProfile = "SELECT bio, skills, galleryImages FROM sitter_public_profile WHERE sitterId = ?";
            try (java.sql.PreparedStatement pstmt = conn.prepareStatement(sqlProfile)) {
                pstmt.setInt(1, user.getUserId());
                try (java.sql.ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        bio = rs.getString("bio") != null ? rs.getString("bio") : "";
                        savedSkills = rs.getString("skills") != null ? rs.getString("skills") : "";
                        rawGallery = rs.getString("galleryImages") != null ? rs.getString("galleryImages") : "";
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="utf-8"/>
        <meta content="width=device-width, initial-scale=1.0" name="viewport"/>
        <title>Edit Profile - PawStay</title>

        <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;700;800&family=Noto+Sans:wght@400;500;700&display=swap" rel="stylesheet"/>
        <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&display=swap" rel="stylesheet"/>
        <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">

        <style>
            /* TABBED NAVIGATION CSS */
            .tab-container {
                display: flex;
                gap: 1rem;
                margin-bottom: 2rem;
                border-bottom: 2px solid var(--border-color);
                overflow-x: auto; /* Handles small screens */
            }
            .tab-btn {
                background: none;
                border: none;
                padding: 1rem 1.5rem;
                font-size: 1rem;
                font-weight: 600;
                color: var(--text-muted);
                cursor: pointer;
                display: inline-flex;
                align-items: center;
                gap: 0.5rem;
                border-bottom: 3px solid transparent;
                transition: all 0.2s ease;
                white-space: nowrap;
            }
            .tab-btn:hover {
                color: var(--color-primary);
            }
            .tab-btn.active {
                color: var(--color-primary);
                border-bottom: 3px solid var(--color-primary);
            }
            .tab-content {
                animation: fadeIn 0.3s ease-in-out;
            }
            @keyframes fadeIn {
                from {
                    opacity: 0;
                    transform: translateY(5px);
                }
                to {
                    opacity: 1;
                    transform: translateY(0);
                }
            }
        </style>
    </head>
    <body>
        <div class="page-wrapper">
            <jsp:include page="navbar.jsp" />

            <main class="container main-content" style="margin-top: 2rem; margin-bottom: 2rem;">

                <% if (request.getParameter("msg") != null) { %>
                <div style="background: #dcfce7; color: #166534; padding: 1rem; border-radius: 8px; margin-bottom: 1.5rem; font-weight: bold; text-align: center;">
                    <span class="material-symbols-outlined" style="vertical-align: middle;">check_circle</span> 
                    Profile updated successfully!
                </div>
                <% } %>

                <div class="layout-sidebar">
                    <div class="card card-padding">
                        <h1 style="font-size: 1.5rem; font-weight: 800; margin-bottom: 1.5rem; color: var(--text-main);">Manage Your Account</h1>

                        <div class="tab-container">
                            <button class="tab-btn active" onclick="openTab(event, 'PersonalInfo')">
                                <span class="material-symbols-outlined">person</span> Personal Info
                            </button>

                            <% if ("SITTER".equals(user.getRole())) { %>
                            <button class="tab-btn" onclick="openTab(event, 'ServiceSettings')">
                                <span class="material-symbols-outlined">tune</span> Service Settings
                            </button>
                            <button class="tab-btn" onclick="openTab(event, 'PublicProfile')">
                                <span class="material-symbols-outlined">public</span> Public Profile
                            </button>
                            <% }%>
                        </div>


                        <!--Personal Information Tab-->
                        <div id="PersonalInfo" class="tab-content" style="display: block;">
                            <form id="personalInfoForm" action="<%= request.getContextPath() %>/ProfileServlet" method="post" enctype="multipart/form-data" class="flex-col gap-2">
                                <input type="hidden" name="action" value="updateBasicInfo">

                                <h3 class="text-sm font-bold text-muted uppercase tracking-wider mb-2">Basic Details</h3>
                                <div class="grid-2">
                                    <div class="form-group">
                                        <label class="form-label">Full Name</label>
                                        <input class="form-control" name="name" value="<%= user.getName()%>" required/>
                                    </div>
                                    <div class="form-group">
                                        <label class="form-label">Phone Number</label>
                                        <input class="form-control" name="phone" value="<%= phone%>" placeholder="+1 234 567 890" required/>
                                    </div>
                                </div>

                                <div class="form-group">
                                    <label class="form-label">Email Address (Read Only)</label>
                                    <input class="form-control" value="<%= user.getEmail()%>" disabled style="background-color: #f3f4f6; cursor: not-allowed;"/>
                                </div>

                                <div class="form-group">
                                    <label class="form-label">Profile Picture (JPG/PNG)</label>
                                    <input type="file" class="form-control" name="profileImage" accept="image/*" style="padding: 10px;"/>
                                    <p class="text-xs text-muted" style="margin-top: 4px;">Leave blank if you do not want to change your current picture.</p>
                                </div>

                                <div style="border-top: 1px solid var(--border-color); margin: 1.5rem 0;"></div>
                                <h3 class="text-sm font-bold text-muted uppercase tracking-wider mb-2">Location / Address</h3>

                                <div class="form-group">
                                    <label class="form-label">Unit / Building Name <span class="text-muted">(Optional)</span></label>
                                    <input class="form-control" name="unitNo" value="<%= unitNo%>" placeholder="e.g., No 12, Block B, Pangsapuri Ria"/>
                                </div>

                                <div class="form-group">
                                    <label class="form-label">Street Name</label>
                                    <input class="form-control" name="streetName" value="<%= street%>" placeholder="e.g., Jalan SS 15/4" required/>
                                    <small style="font-size: 0.8rem; color: var(--text-muted); margin-top: 4px; display: block;">
                                        Use exact street names for accurate map pins (e.g., 'Jalan', not 'Jln').
                                    </small>
                                </div>

                                <div class="grid-2">
                                    <div class="form-group">
                                        <label class="form-label">City</label>
                                        <input class="form-control" name="city" value="<%= city%>" required/>
                                    </div>
                                    <div class="form-group">
                                        <label class="form-label">State</label>
                                        <input class="form-control" name="state" value="<%= state%>" required/>
                                    </div>
                                </div>

                                <div class="form-group">
                                    <label class="form-label">Zip Code</label>
                                    <input class="form-control" name="zipCode" value="<%= zip%>" required/>
                                </div>

                                <% if ("SITTER".equals(user.getRole())) { %>
                                <div class="form-group mt-4" style="background: #fffbeb; padding: 1.25rem; border-left: 4px solid #f59e0b; border-radius: 4px;">
                                    <label class="form-label font-bold text-amber-700" style="margin-bottom: 4px;">Updating your Address?</label>
                                    <p class="text-xs text-muted mb-3">Address changes require Admin verification. Your live profile will not update until approved. <b>You must upload 2-5 new environment photos</b> to verify your new location.</p>
                                    <input type="file" id="addressProofs" name="updateProofs" multiple accept="image/*" class="form-control" style="background: white;">
                                    <p id="addressProofError" style="display: none; color: #dc2626; font-size: 0.85rem; font-weight: bold; margin-top: 8px;">
                                        <span class="material-symbols-outlined" style="font-size: 14px; vertical-align: middle;">error</span> You modified your address! You must attach proof images before saving.
                                    </p>
                                </div>
                                <% } %>

                                <div style="margin-top: 1rem;">
                                    <button type="submit" class="btn btn-primary font-bold">Save Personal Info</button>
                                </div>
                            </form>
                        </div>

                        <!--Service Setting Tab-->
                        <% if ("SITTER".equals(user.getRole())) {%>
                        <div id="ServiceSettings" class="tab-content" style="display: none;">
                            <form id="serviceSettingsForm" action="<%= request.getContextPath() %>/ProfileServlet" method="post" enctype="multipart/form-data" class="flex-col gap-2">
                                <input type="hidden" name="action" value="updateServiceSettings">

                                <div style="background: #eff6ff; border: 1px solid #bfdbfe; padding: 1.5rem; border-radius: 8px; margin-bottom: 1.5rem;">
                                    <div class="form-group mb-3">
                                        <label class="form-label font-bold" style="color: #1e3a8a;">Pet Preferences (Halal Option)</label>
                                        <p class="text-sm" style="color: #3b82f6; margin-bottom: 10px;">Select which pets you are comfortable hosting or working with across all services.</p>
                                        <select name="acceptedPets" class="form-control" required style="border-color: #93c5fd;">
                                            <option value="Both" <%= "Both".equals(acceptedPets) ? "selected" : ""%>>I accept both Dogs and Cats</option>
                                            <option value="Cats Only" <%= "Cats Only".equals(acceptedPets) ? "selected" : ""%>>Cats Only (Muslim/Halal Preference)</option>
                                            <option value="Dogs Only" <%= "Dogs Only".equals(acceptedPets) ? "selected" : ""%>>Dogs Only</option>
                                        </select>
                                    </div>
                                </div>

                                <div class="grid-2">
                                    <div class="form-group mb-0">
                                        <label class="form-label font-bold">Max Home Capacity</label>
                                        <p class="text-xs text-muted mb-2">Total pets allowed in your home at once.</p>
                                        <input type="number" name="maxHomeCapacity" class="form-control" min="1" value="<%= maxHome%>" required>
                                    </div>
                                    <div class="form-group mb-0">
                                        <label class="form-label font-bold">Max Walking Capacity</label>
                                        <p class="text-xs text-muted mb-2">Total dogs you can safely walk at once.</p>
                                        <input type="number" name="maxWalkingCapacity" class="form-control" min="1" value="<%= maxWalk%>" required>
                                    </div>
                                </div>

                                <div class="form-group mt-4" style="background: #fffbeb; padding: 1.25rem; border-left: 4px solid #f59e0b; border-radius: 4px;">
                                    <label class="form-label font-bold text-amber-700" style="margin-bottom: 4px;">Updating your Capacities or Preferences?</label>
                                    <p class="text-xs text-muted mb-3">Capacity changes require Admin verification. Your live limits will not update until approved. <b>You must upload 2-5 new environment photos</b> to prove your home can safely handle the new capacity.</p>
                                    <input type="file" id="capacityProofs" name="updateProofs" multiple accept="image/*" class="form-control" style="background: white;">
                                    <p id="capacityProofError" style="display: none; color: #dc2626; font-size: 0.85rem; font-weight: bold; margin-top: 8px;">
                                        <span class="material-symbols-outlined" style="font-size: 14px; vertical-align: middle;">error</span> You modified your capacity! You must attach proof images before saving.
                                    </p>
                                </div>

                                <div style="margin-top: 1.5rem;">
                                    <button type="submit" class="btn btn-primary font-bold">Save Service Settings</button>
                                </div>
                            </form>
                        </div>
                        
                                    
                        <!--Public Profile Tab-->
                        <div id="PublicProfile" class="tab-content" style="display: none;">
                            <form id="publicProfileForm" action="<%= request.getContextPath() %>/ProfileServlet" method="post" enctype="multipart/form-data" class="flex-col gap-2">
                                <input type="hidden" id="publicProfileAction" name="action" value="updatePublicProfile">
                                <input type="hidden" id="deleteImageName" name="imageName" value="">

                                <div class="form-group mb-4">
                                    <label class="form-label font-bold">About Me (Bio)</label>
                                    <p class="text-xs text-muted mb-2">Tell pet owners about your experience, your home environment, and why you love animals!</p>
                                    <textarea name="bio" class="form-control" rows="6" required><%= bio%></textarea>
                                </div>

                                <div class="form-group mb-4">
                                    <label class="form-label font-bold mb-3 block">My Skills & Attributes</label>
                                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 1rem; background: #f8fafc; padding: 1.5rem; border: 1px solid var(--border-color); border-radius: 8px;">
                                        <label style="cursor: pointer;"><input type="checkbox" name="skills" value="Playful & Energetic" <%= savedSkills.contains("Playful & Energetic") ? "checked" : ""%>> Playful & Energetic</label>
                                        <label style="cursor: pointer;"><input type="checkbox" name="skills" value="Senior Dog Experience" <%= savedSkills.contains("Senior Dog Experience") ? "checked" : ""%>> Senior Dog Experience</label>
                                        <label style="cursor: pointer;"><input type="checkbox" name="skills" value="Puppy Care" <%= savedSkills.contains("Puppy Care") ? "checked" : ""%>> Puppy Care</label>
                                        <label style="cursor: pointer;"><input type="checkbox" name="skills" value="Anxious Pet Experience" <%= savedSkills.contains("Anxious Pet Experience") ? "checked" : ""%>> Anxious Pet Experience</label>
                                        <label style="cursor: pointer;"><input type="checkbox" name="skills" value="Has Fenced Yard" <%= savedSkills.contains("Has Fenced Yard") ? "checked" : ""%>> Has Fenced Yard</label>
                                        <label style="cursor: pointer;"><input type="checkbox" name="skills" value="No Children Present" <%= savedSkills.contains("No Children Present") ? "checked" : ""%>> No Children Present</label>
                                        <label style="cursor: pointer;"><input type="checkbox" name="skills" value="Provides Daily Photos" <%= savedSkills.contains("Provides Daily Photos") ? "checked" : ""%>> Provides Daily Photos</label>
                                        <label style="cursor: pointer;"><input type="checkbox" name="skills" value="Constant Supervision" <%= savedSkills.contains("Constant Supervision (WFH)") ? "checked" : ""%>> Constant Supervision (WFH)</label>
                                    </div>
                                </div>
                                
                                
                                <div class="form-group mb-4">
                                    <label class="form-label font-bold mb-2 block">Manage Existing Photos</label>
                                    <div style="display: grid; grid-template-columns: repeat(auto-fill, minmax(120px, 1fr)); gap: 1rem;">
                                        <%
                                            int currentImgCount = 0;
                                            if (rawGallery != null && !rawGallery.trim().isEmpty()) {
                                                String[] currentImages = rawGallery.split(",");
                                                for (String img : currentImages) {
                                                    if (img == null || img.trim().isEmpty()) {
                                                        continue;
                                                    }
                                                    currentImgCount++;
                                                    String imgUrl = request.getContextPath() + "/images/Gallery/" + img.trim();
                                        %>
                                        <div style="position: relative; aspect-ratio: 1/1; border-radius: 8px; overflow: hidden; border: 1px solid var(--border-color);">
                                            <img src="<%= imgUrl%>" style="width: 100%; height: 100%; object-fit: cover;">
                                            <button type="button" onclick="openDeleteModal('<%= img.trim()%>')" style="position: absolute; top: 5px; right: 5px; background: rgba(220, 38, 38, 0.9); color: white; border: none; border-radius: 50%; width: 28px; height: 28px; display: flex; align-items: center; justify-content: center; cursor: pointer; transition: transform 0.1s;" onmouseover="this.style.transform = 'scale(1.1)'" onmouseout="this.style.transform = 'scale(1)'">
                                                <span class="material-symbols-outlined" style="font-size: 16px;">delete</span>
                                            </button>
                                        </div>
                                        <%
                                            }
                                        } else {
                                        %>
                                        <p class="text-sm text-muted">You have no photos in your gallery.</p>
                                        <% } %>
                                    </div>
                                </div>

                                <div class="form-group mb-4">
                                    <label class="form-label font-bold">Add Public Gallery Photos (Max 10)</label>
                                    <p class="text-xs text-muted mb-2">Upload high-quality photos of yourself interacting with pets, or pictures of your pet-friendly home.</p>

                                    <% if (currentImgCount > 10) { %>
                                    <div style="background: #fef2f2; border: 1px solid #fca5a5; padding: 12px; border-radius: 6px; color: #991b1b; font-size: 0.85rem; font-weight: bold; margin-bottom: 8px;">
                                        <span class="material-symbols-outlined" style="vertical-align: middle; font-size: 18px; margin-right: 4px;">warning</span>
                                        You have reached the maximum of 10 photos. Please delete an existing photo to upload a new one.
                                    </div>
                                    <input type="file" class="form-control" disabled style="padding: 10px; opacity: 0.6; cursor: not-allowed;">
                                    <% } else {%>
                                    <input type="file" name="galleryUpload" class="form-control" multiple accept="image/png, image/jpeg" style="padding: 10px;">
                                    <p class="text-xs" style="color: var(--color-primary); font-weight: bold; margin-top: 5px;">You can upload <%= 10 - currentImgCount%> more photo(s).</p>
                                    <% } %>
                                </div>

                                <div style="margin-top: 1rem;">
                                    <button type="submit" class="btn btn-primary font-bold">Update Public Profile</button>
                                </div>
                            </form>
                        </div>
                        <% }%> </div>

                    <div>
                        <div class="card card-padding" style="background-color: var(--color-primary); color: white;">
                            <h3 class="font-bold text-lg mb-2">Why do we need this?</h3>
                            <p class="text-sm opacity-90" style="line-height: 1.6;">
                                We use your address to show relevant sitters near you and to verify the location of service providers. Your public profile helps you stand out to pet owners!
                            </p>
                        </div>
                    </div>

                </div>
            </main>
        </div>
        <jsp:include page="footer.jsp" />                  
        <div id="deleteConfirmModal" style="display: none; position: fixed; top: 0; left: 0; width: 100vw; height: 100vh; background-color: rgba(0, 0, 0, 0.5); z-index: 9999; justify-content: center; align-items: center; backdrop-filter: blur(2px);">
            <div style="background-color: var(--bg-body, #fff); padding: 2rem; border-radius: 12px; max-width: 400px; width: 90%; text-align: center; box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.1);">
                <div style="width: 60px; height: 60px; border-radius: 50%; background-color: #fef2f2; color: #dc2626; display: flex; justify-content: center; align-items: center; margin: 0 auto 1rem auto;">
                    <span class="material-symbols-outlined" style="font-size: 32px;">delete_forever</span>
                </div>
                <h2 style="font-weight: 800; font-size: 1.25rem; margin-bottom: 0.5rem; color: var(--text-main);">Delete this photo?</h2>
                <p style="color: var(--text-muted); font-size: 0.95rem; line-height: 1.5; margin-bottom: 1.5rem;">
                    Are you sure you want to remove this image from your public gallery? This action cannot be undone.
                </p>
                <div style="display: flex; gap: 1rem;">
                    <button onclick="closeDeleteModal()" style="flex: 1; background: #f1f5f9; color: #475569; padding: 0.75rem; border: none; border-radius: 8px; font-weight: bold; cursor: pointer;">Cancel</button>
                    <button onclick="confirmDeletion()" style="flex: 1; background: #dc2626; color: white; padding: 0.75rem; border: none; border-radius: 8px; font-weight: bold; cursor: pointer;">Yes, Delete</button>
                </div>
            </div>
        </div>
        <script>
            function openTab(evt, tabName) {
                // Hide all tab content
                var tabcontent = document.getElementsByClassName("tab-content");
                for (var i = 0; i < tabcontent.length; i++) {
                    tabcontent[i].style.display = "none";
                }

                // Remove the active class from all buttons
                var tablinks = document.getElementsByClassName("tab-btn");
                for (var i = 0; i < tablinks.length; i++) {
                    tablinks[i].classList.remove("active");
                }

                // Show the clicked tab and add active class to button
                document.getElementById(tabName).style.display = "block";
                evt.currentTarget.classList.add("active");
            }

            // Function to handle image deletion safely without nested forms
            function deleteImage(imageName) {
                if (confirm('Are you sure you want to delete this photo?')) {
                    // Change the action to the delete route
                    document.getElementById('publicProfileAction').value = 'deleteGalleryImage';
                    // Inject the specific image name they want to delete
                    document.getElementById('deleteImageName').value = imageName;
                    // Submit the main form
                    document.getElementById('publicProfileForm').submit();
                }
            }

            // MODAL LOGIC
            let imageToDelete = "";

            function openDeleteModal(imageName) {
                imageToDelete = imageName;
                document.getElementById('deleteConfirmModal').style.display = 'flex';
            }

            function closeDeleteModal() {
                imageToDelete = "";
                document.getElementById('deleteConfirmModal').style.display = 'none';
            }

            function confirmDeletion() {
                if (imageToDelete !== "") {
                    document.getElementById('publicProfileAction').value = 'deleteGalleryImage';
                    document.getElementById('deleteImageName').value = imageToDelete;
                    document.getElementById('publicProfileForm').submit();
                }
            }

            // ==========================================
            // SHADOW UPDATE FRONTEND VALIDATION
            // ==========================================

            // 1. Capture original Address values on page load
            const origAddress = {
                unitNo: document.querySelector('[name="unitNo"]').value,
                streetName: document.querySelector('[name="streetName"]').value,
                city: document.querySelector('[name="city"]').value,
                state: document.querySelector('[name="state"]').value,
                zipCode: document.querySelector('[name="zipCode"]').value
            };

            document.getElementById('personalInfoForm').addEventListener('submit', function (e) {
                const currentAddress = {
                    unitNo: document.querySelector('[name="unitNo"]').value,
                    streetName: document.querySelector('[name="streetName"]').value,
                    city: document.querySelector('[name="city"]').value,
                    state: document.querySelector('[name="state"]').value,
                    zipCode: document.querySelector('[name="zipCode"]').value
                };

                const isChanged = JSON.stringify(origAddress) !== JSON.stringify(currentAddress);
                const fileInput = document.getElementById('addressProofs');

                // ONLY validate if the file input exists (meaning they are a Sitter)
                if (fileInput) {
                    const errorMsg = document.getElementById('addressProofError');
                    if (isChanged && fileInput.files.length === 0) {
                        e.preventDefault();
                        errorMsg.style.display = "block";
                        fileInput.style.border = "2px solid #dc2626";
                        fileInput.style.backgroundColor = "#fef2f2";
                        fileInput.scrollIntoView({behavior: 'smooth', block: 'center'});
                    } else {
                        errorMsg.style.display = "none";
                    }
                }
            });

            // 2. Capture original Capacity values on page load
            const origCapacity = {
                home: document.querySelector('[name="maxHomeCapacity"]').value,
                walk: document.querySelector('[name="maxWalkingCapacity"]').value
            };

            document.getElementById('serviceSettingsForm').addEventListener('submit', function (e) {
                const currentCapacity = {
                    home: document.querySelector('[name="maxHomeCapacity"]').value,
                    walk: document.querySelector('[name="maxWalkingCapacity"]').value
                };

                const isChanged = JSON.stringify(origCapacity) !== JSON.stringify(currentCapacity);
                const fileInput = document.getElementById('capacityProofs');
                const errorMsg = document.getElementById('capacityProofError');

                if (isChanged && fileInput.files.length === 0) {
                    e.preventDefault();
                    errorMsg.style.display = "block"; // Show inline error
                    fileInput.style.border = "2px solid #dc2626";
                    fileInput.style.backgroundColor = "#fef2f2";
                    fileInput.scrollIntoView({behavior: 'smooth', block: 'center'});
                } else {
                    errorMsg.style.display = "none";
                }
            });
        </script>
    </body>
</html>