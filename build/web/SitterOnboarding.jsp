<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User, model.Address, dao.AddressDAO" %>
<%
    // 1. Session Check
    User user = (User) session.getAttribute("user");
    if (user == null || !"SITTER".equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    // 2. Fetch existing data for pre-filling
    String icNumber = "";
    String emergencyContact = "";
    int maxHome = 1;
    int maxWalk = 1;
    String acceptedPets = "Both";
    String existingProofs = "";
    boolean isRejected = false;
    boolean hasProofs = false;

    // Fetch Address data
    String unitNo = "";
    String street = "";
    String city = "";
    String state = "";
    String zipCode = "";

    AddressDAO addrDAO = new AddressDAO();
    Address addr = addrDAO.getAddressByUserId(user.getUserId());
    if (addr != null) {
        unitNo = addr.getUnitNo() != null ? addr.getUnitNo() : "";
        street = addr.getStreet() != null ? addr.getStreet() : "";
        city = addr.getCity() != null ? addr.getCity() : "";
        state = addr.getState() != null ? addr.getState() : "";
        zipCode = addr.getZipCode() != null ? addr.getZipCode() : "";
    }

    try (java.sql.Connection conn = util.DBConnection.getConnection()) {
        String sql = "SELECT icNumber, emergencyContact, maxHomeCapacity, maxWalkingCapacity, acceptedPets, applicationStatus, environmentProofImage FROM sitter_details WHERE sitterId = ?";
        try (java.sql.PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, user.getUserId());
            try (java.sql.ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    icNumber = rs.getString("icNumber") != null ? rs.getString("icNumber") : "";
                    emergencyContact = rs.getString("emergencyContact") != null ? rs.getString("emergencyContact") : "";
                    maxHome = rs.getInt("maxHomeCapacity") > 0 ? rs.getInt("maxHomeCapacity") : 1;
                    maxWalk = rs.getInt("maxWalkingCapacity") > 0 ? rs.getInt("maxWalkingCapacity") : 1;
                    acceptedPets = rs.getString("acceptedPets") != null ? rs.getString("acceptedPets") : "Both";

                    existingProofs = rs.getString("environmentProofImage") != null ? rs.getString("environmentProofImage") : "";
                    hasProofs = !existingProofs.trim().isEmpty();

                    if ("REJECTED".equalsIgnoreCase(rs.getString("applicationStatus"))) {
                        isRejected = true;
                    }
                }
            }
        }
    } catch (Exception e) {
        e.printStackTrace();
    }
%>
<!DOCTYPE html>
<html class="light" lang="en">
    <head>
        <meta charset="utf-8"/>
        <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
        <title>Sitter Verification - PawStay</title>
        <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;700;800&display=swap" rel="stylesheet"/>
        <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&display=swap" rel="stylesheet"/>
        <link rel="stylesheet" href="<%= request.getContextPath()%>/style.css">
    </head>
    <body style="background-color: #f8fafc;">
        <jsp:include page="navbar.jsp" />
        <div style="min-height: 100vh; width: 100%; display: flex; flex-direction: column; justify-content: center; align-items: center; padding: 4rem 2rem;">

            <div style="max-width: 1000px; width: 100%; margin: 0 auto;">
                <div class="text-center mb-5">
                    <h1 class="font-bold text-3xl" style="color: var(--color-primary); margin-bottom: 0.5rem;">Complete Your Sitter Profile</h1>
                    <p class="text-muted text-lg">For the safety of our pets and community, we require a quick verification.</p>
                </div>

                <div class="card" style="padding: 3rem; border-top: 4px solid var(--color-primary); box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.1); border-radius: 12px; background: white;">

                    <% if (isRejected) { %>
                    <div style="background-color: #fef2f2; border: 1px solid #fca5a5; padding: 1.5rem; border-radius: 8px; margin-bottom: 2.5rem; display: flex; align-items: flex-start; gap: 1rem;">
                        <span class="material-symbols-outlined" style="color: #dc2626; font-size: 32px;">error</span>
                        <div>
                            <h4 style="color: #991b1b; font-weight: 800; margin: 0 0 4px 0; font-size: 1.1rem;">Previous Application Rejected</h4>
                            <p style="color: #b91c1c; font-size: 0.95rem; margin: 0; line-height: 1.5;">
                                Your previous background submission did not meet PawStay's safety requirements. Please double-check your details below and upload <b>new environment proofs</b> to resubmit your application.
                            </p>
                        </div>
                    </div>
                    <% }%>

                    <form action="<%= request.getContextPath()%>/OnboardingServlet" method="POST" enctype="multipart/form-data" style="display: grid; grid-template-columns: 1fr 1fr; gap: 3rem;">

                        <div class="flex-col gap-4">
                            <h3 class="font-bold text-xl border-bottom pb-3 mb-2">Background Details</h3>

                            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 1.5rem;">
                                <div class="form-group">
                                    <label class="font-bold text-sm mb-1 block">IC Number</label>
                                    <input type="text" name="icNumber" class="form-control" placeholder="e.g. 010203-11-2233" required 
                                           pattern="\d{6}-\d{2}-\d{4}" 
                                           title="Format must be XXXXXX-XX-XXXX" 
                                           maxlength="14"
                                           value="<%= icNumber%>"
                                           style="width: 100%; padding: 0.85rem; border-radius: 8px; border: 1px solid #e2e8f0; background-color: #f8fafc; color: #334155;">
                                </div>
                                <div class="form-group">
                                    <label class="font-bold text-sm mb-1 block">Emergency Contact</label>
                                    <input type="text" name="emergencyContact" class="form-control" placeholder="e.g. 012-3456789" required 
                                           pattern="^01\d-\d{7,8}$" 
                                           title="Format must be 01X-XXXXXXX or 01X-XXXXXXXX" 
                                           maxlength="12"
                                           value="<%= emergencyContact%>"
                                           style="width: 100%; padding: 0.85rem; border-radius: 8px; border: 1px solid #e2e8f0; background-color: #f8fafc; color: #334155;">
                                </div>
                            </div>

                            <div style="grid-column: 1 / -1; margin-top: 1rem;">
                                <h4 class="font-bold text-md mb-2">Location / Address</h4>
                                <div class="form-group mb-3">
                                    <label class="font-bold text-sm mb-1 block">Unit / Building Name <span class="text-muted">(Optional)</span></label>
                                    <input type="text" name="unitNo" class="form-control" value="<%= unitNo%>" placeholder="e.g., No 12, Block B, Pangsapuri Ria" style="width: 100%; padding: 0.85rem; border-radius: 8px; border: 1px solid #e2e8f0; background-color: #f8fafc; color: #334155;">
                                </div>
                                <div class="form-group mb-3">
                                    <label class="font-bold text-sm mb-1 block">Street Name</label>
                                    <input type="text" name="streetName" class="form-control" value="<%= street%>" placeholder="e.g., Jalan SS 15/4" required style="width: 100%; padding: 0.85rem; border-radius: 8px; border: 1px solid #e2e8f0; background-color: #f8fafc; color: #334155;">
                                </div>
                                <div class="grid-2" style="display: grid; grid-template-columns: 1fr 1fr; gap: 1.5rem; margin-bottom: 1.5rem;">
                                    <div class="form-group">
                                        <label class="font-bold text-sm mb-1 block">City</label>
                                        <input type="text" name="city" class="form-control" value="<%= city%>" required style="width: 100%; padding: 0.85rem; border-radius: 8px; border: 1px solid #e2e8f0; background-color: #f8fafc; color: #334155;">
                                    </div>
                                    <div class="form-group">
                                        <label class="font-bold text-sm mb-1 block">State</label>
                                        <input type="text" name="state" class="form-control" value="<%= state%>" required style="width: 100%; padding: 0.85rem; border-radius: 8px; border: 1px solid #e2e8f0; background-color: #f8fafc; color: #334155;">
                                    </div>
                                </div>
                                <div class="form-group mb-3">
                                    <label class="font-bold text-sm mb-1 block">Zip Code</label>
                                    <input type="text" name="zipCode" class="form-control" value="<%= zipCode%>" required style="width: 100%; padding: 0.85rem; border-radius: 8px; border: 1px solid #e2e8f0; background-color: #f8fafc; color: #334155;">
                                </div>
                            </div>

                            <div class="form-group" style="grid-column: 1 / -1; margin-bottom: 1.5rem;">
                                <label class="font-bold text-sm mb-2 block"><h3 style="margin:0;"> Pet Preferences </h3></label>
                                <p class="text-xs text-muted mb-3">Please select the types of pets you are willing to host or walk. Muslim sitters can utilize this to ensure they only receive cat bookings.</p>

                                <div style="display: flex; gap: 1rem; flex-wrap: wrap;">
                                    <label style="flex: 1; min-width: 150px; background: #f8fafc; padding: 1rem; border: 1px solid var(--border-color); border-radius: 8px; cursor: pointer; display: flex; align-items: center; gap: 0.5rem; transition: background 0.2s;">
                                        <input type="radio" name="acceptedPets" value="Cats Only" required style="width: 18px; height: 18px;" <%= "Cats Only".equals(acceptedPets) ? "checked" : ""%>>
                                        <span class="font-bold text-sm" style="color: var(--text-main);">Cats Only</span>
                                    </label>

                                    <label style="flex: 1; min-width: 150px; background: #f8fafc; padding: 1rem; border: 1px solid var(--border-color); border-radius: 8px; cursor: pointer; display: flex; align-items: center; gap: 0.5rem; transition: background 0.2s;">
                                        <input type="radio" name="acceptedPets" value="Dogs Only" required style="width: 18px; height: 18px;" <%= "Dogs Only".equals(acceptedPets) ? "checked" : ""%>>
                                        <span class="font-bold text-sm" style="color: var(--text-main);">Dogs Only</span>
                                    </label>

                                    <label style="flex: 1; min-width: 150px; background: #f8fafc; padding: 1rem; border: 1px solid var(--border-color); border-radius: 8px; cursor: pointer; display: flex; align-items: center; gap: 0.5rem; transition: background 0.2s;">
                                        <input type="radio" name="acceptedPets" value="Both" required style="width: 18px; height: 18px;" <%= "Both".equals(acceptedPets) ? "checked" : ""%>>
                                        <span class="font-bold text-sm" style="color: var(--text-main);">Cats & Dogs</span>
                                    </label>
                                </div>
                            </div>

                            <h3 class="font-bold text-md ">Capacity Verification</h3>
                            <p class="text-xs text-muted mb-2">To ensure pet safety, please set your requested capacities and upload <b>2 to 5 photos</b> of your home environment (e.g., living room, fenced yard) as proof.</p>

                            <div class="flex-row gap-3 mb-3">
                                <div class="form-group flex-1">
                                    <label class="text-sm font-bold">Max Pets at Home</label>
                                    <input type="number" name="maxHomeCapacity" min="1" max="10" required class="form-control" value="<%= maxHome%>" style="width: 100%; padding: 8px; border: 1px solid var(--border-color); border-radius: 6px;">
                                </div>
                                <div class="form-group flex-1">
                                    <label class="text-sm font-bold">Max Dogs per Walk</label>
                                    <input type="number" name="maxWalkingCapacity" min="1" max="5" required class="form-control" value="<%= maxWalk%>" style="width: 100%; padding: 8px; border: 1px solid var(--border-color); border-radius: 6px;">
                                </div>
                            </div>

                            <div class="form-group">
                                <label class="text-sm font-bold">Upload Environment Proof (Select 2-5 Images)</label>

                                <% if (hasProofs) { %>
                                <div style="margin-top: 0.5rem; margin-bottom: 1rem; padding: 1rem; background: #f8fafc; border: 1px solid var(--border-color); border-radius: 8px;">
                                    <p class="text-xs font-bold text-muted mb-2" style="text-transform: uppercase;">Currently Uploaded Proofs:</p>
                                    <div style="display: flex; gap: 10px; overflow-x: auto; padding-bottom: 5px;">
                                        <%
                                            String[] proofs = existingProofs.split(",");
                                            for (String p : proofs) {
                                                if (p == null || p.trim().isEmpty()) {
                                                    continue;
                                                }
                                                String imgUrl = request.getContextPath() + "/images/Proofs/" + p.trim();
                                        %>
                                        <img src="<%= imgUrl%>" style="width: 80px; height: 80px; object-fit: cover; border-radius: 6px; border: 1px solid #cbd5e1; box-shadow: 0 1px 3px rgba(0,0,0,0.1);">
                                        <%  } %>
                                    </div>
                                    <p class="text-xs mt-2" style="color: #64748b;"><i>If you do not upload new files below, we will keep these existing photos.</i></p>
                                </div>
                                <% }%>

                                <input type="file" id="proofImages" name="proofImages" accept="image/png, image/jpeg" multiple <%= hasProofs ? "" : "required"%> class="form-control" style="width: 100%; padding: 10px; border: 1px dashed var(--color-primary); border-radius: 6px; cursor: pointer;">
                                <p id="fileCountError" style="color: #dc2626; font-size: 0.8rem; font-weight: bold; display: none; margin-top: 5px;">You must select between 2 and 5 images.</p>
                            </div>
                        </div>

                        <div class="flex-col gap-4" style="display: flex; flex-direction: column;">
                            <h3 class="font-bold text-xl border-bottom pb-3 mb-2">Terms and Conditions</h3>

                            <div style="height: 695px; padding: 1.5rem; border: 1px solid var(--border-color); border-radius: 8px; background-color: #f8fafc; font-size: 0.95rem; line-height: 1.7; color: var(--text-muted); margin-bottom: 10px; overflow-y: auto;">
                                <p class="mb-3 text-main"><strong>1. Independent Contractor Status</strong></p>
                                <p class="mb-2">By registering as a Sitter on PawStay, you acknowledge that you are an independent contractor and not an employee of PawStay. You are solely responsible for your own schedule, services provided, and tax liabilities.</p>

                                <p class="font-bold mb-3 text-main"><strong>2. Platform Fees and Commission</strong></p>
                                <p class="mb-2">PawStay provides the platform, marketing, and secure payment processing for your services. In exchange, PawStay retains a standard <strong>10% commission</strong> on all completed bookings. The remaining 90% of the total booking price will be credited to your Sitter Payout account.</p>

                                <p class="font-bold mb-3 text-main"><strong>3. Background Verification and Safety</strong></p>
                                <p class="mb-2">You agree to provide accurate identification (IC Number) and address details for safety verification. You agree to maintain a safe, secure, and clean environment for all pets under your care.</p>

                                <p class="font-bold mb-3 text-main"><strong>4. Zero Tolerance Policy</strong></p>
                                <p class="mb-2">PawStay maintains a zero-tolerance policy for animal neglect, abuse, or fraudulent listings. Violation of these terms will result in immediate account termination.</p>

                                <!-- NEW SECTION ADDED FOR PHASE 4 COMPLIANCE -->
                                <p class="font-bold mb-3 text-main"><strong>5. Acceptance Rates and Service Visibility Transparency</strong></p>
                                <p>To preserve marketplace integrity and reward operational responsiveness, you acknowledge that PawStay tracks performance metrics, including your platform response behavior and base service pricing. Letting booking requests expire or maintaining an uncompetitive pricing profile directly impacts your account score, which the system dynamically factors into public service search visibility and ranking algorithms.</p>
                            </div>

                            <div class="flex-row gap-3 align-center mt-2 mb-2" style="background-color: #eff6ff; padding: 1.2rem; border-radius: 8px; border: 1px solid #bfdbfe;">
                                <input type="checkbox" name="tncAccepted" id="tnc" required style="width: 24px; height: 24px; cursor: pointer; flex-shrink: 0;">
                                <label for="tnc" class="font-bold text-sm" style="cursor: pointer; color: #1e3a8a; line-height: 1.4;">
                                    I have read the Terms and Conditions and agree to the 10% platform commission structure.
                                </label>
                            </div>

                            <button type="submit" class="btn btn-block mt-auto font-bold" style="background-color: var(--color-primary); color: white; padding: 1.2rem; font-size: 1.1rem; border: none; border-radius: 8px; cursor: pointer; transition: background-color 0.2s;">
                                Submit & Verify Account
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>
        <jsp:include page="footer.jsp" />

        <script>
            // Safety check for file uploads
            document.querySelector("form").addEventListener("submit", function (e) {
                const fileInput = document.getElementById("proofImages");
                const errorText = document.getElementById("fileCountError");
                const hasExistingProofs = <%= hasProofs%>;

                if (!hasExistingProofs || fileInput.files.length > 0) {
                    if (fileInput.files.length < 2 || fileInput.files.length > 5) {
                        e.preventDefault();
                        errorText.style.display = "block";
                        fileInput.style.borderColor = "#dc2626";
                    } else {
                        errorText.style.display = "none";
                        fileInput.style.borderColor = "var(--color-primary)";
                    }
                }
            });
        </script>
    </body>
</html>