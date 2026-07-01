<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User, model.Pet, dao.PetDAO, java.util.List" %>
<%
    // 1. Session Check
    User user = (User) session.getAttribute("user");
    if (user == null || !"OWNER".equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    // 2. Fetch pets for this user
    PetDAO petDAO = new PetDAO();
    List<Pet> myPets = petDAO.getPetsByOwner(user.getUserId());
%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <title>Manage Pets - PawStay</title>
        <!-- Fonts & Icons -->
        <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;700;800&amp;family=Noto+Sans:wght@400;500;700&amp;display=swap" rel="stylesheet"/>
        <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&amp;display=swap" rel="stylesheet"/>
        <!-- Global CSS -->
        <link rel="stylesheet" href="<%= request.getContextPath()%>/style.css">

        <script>
            // Toggle Accordion
            function toggleDetails(petId) {
                var details = document.getElementById('details-' + petId);
                var icon = document.getElementById('icon-' + petId);

                // Close others (optional, keeps UI clean)
                // document.querySelectorAll('.pet-details-pane').forEach(el => el.style.display = 'none');

                if (details.style.display === 'none' || details.style.display === '') {
                    details.style.display = 'block';
                    icon.innerHTML = 'expand_less';
                } else {
                    details.style.display = 'none';
                    icon.innerHTML = 'expand_more';
                }
            }

            // Populate Edit Form using Data Attributes (Fixes JS errors)
            function editPet(button) {
                // 1. Get data from button attributes
                var id = button.getAttribute('data-id');
                var name = button.getAttribute('data-name');
                var type = button.getAttribute('data-type');
                var breed = button.getAttribute('data-breed');
                var age = button.getAttribute('data-age');
                var care = button.getAttribute('data-care');

                // 2. Expand card to show user what they picked
                toggleDetails(id);

                // 3. Populate Form
                document.getElementById('formTitle').innerText = 'Edit Pet: ' + name;
                document.getElementById('formAction').value = 'update';
                document.getElementById('petId').value = id;
                document.getElementById('pet_name').value = name;
                document.getElementById('pet_type').value = type;
                document.getElementById('breed').value = breed;
                document.getElementById('age').value = age;
                document.getElementById('care').value = care;

                // 4. Update UI state
                document.getElementById('btnSubmit').innerText = 'Update Pet';
                document.getElementById('btnSubmit').classList.remove('btn-primary');
                document.getElementById('btnSubmit').classList.add('btn-secondary'); // Change color to indicate edit
                document.getElementById('cancelEdit').style.display = 'inline-flex';

                // 5. Scroll to form (Mobile UX)
                if (window.innerWidth < 1024) {
                    document.getElementById('manage-pets-right').scrollIntoView({behavior: "smooth"});
                }
            }

            // Reset Form
            function resetForm() {
                document.getElementById('formTitle').innerText = 'Add New Pet';
                document.getElementById('formAction').value = 'add';
                document.getElementById('petId').value = '';
                document.getElementById('petForm').reset();

                document.getElementById('btnSubmit').innerText = 'Save Pet';
                document.getElementById('btnSubmit').classList.add('btn-primary');
                document.getElementById('btnSubmit').classList.remove('btn-secondary');
                document.getElementById('cancelEdit').style.display = 'none';
            }
        </script>
        <style>
            /* Specific Styles for Accordion */
            .pet-card-expandable {
                cursor: pointer;
                transition: all 0.2s;
                border-left: 4px solid transparent;
            }
            .pet-card-expandable:hover {
                border-color: var(--color-primary);
                background-color: #fafafa;
            }
            .pet-details-pane {
                display: none;
                margin-top: 1rem;
                padding-top: 1rem;
                border-top: 1px solid var(--border-color);
            }
        </style>
    </head>
    <body>
        <div class="page-wrapper">
            <jsp:include page="navbar.jsp" />

            <main class="container main-content" style="margin-top: 2rem; margin-bottom: 2rem;">
                <!-- LAYOUT: Used 'layout-sidebar' which is defined as 2fr 1fr grid in global CSS -->
                <div class="layout-sidebar">

                    <!-- LEFT COLUMN: Pet List -->
                    <div class="flex-col gap-2">
                        <div class="mb-2">
                            <h1 style="font-size: 1.75rem; font-weight: 800; color: var(--text-main);">My Pets</h1>
                            <p class="text-muted">Click on a pet card to view details or edit.</p>
                        </div>

                        <div class="flex-col gap-2">
                            <% if (myPets.isEmpty()) { %>
                            <div class="card card-padding text-center">
                                <span class="material-symbols-outlined icon-lg text-muted">pets</span>
                                <p class="text-muted mt-2">You haven't added any pets yet.</p>
                            </div>
                            <% } else { %>
                            <% for (Pet p : myPets) {
                                    String careInstructions = (p.getCareInstructions() != null) ? p.getCareInstructions() : "";
                            %>
                            <!-- Pet Card -->
                            <div class="card pet-card-expandable" style="padding: 0.5rem 1.25rem;" onclick="toggleDetails('<%= p.getPetId()%>')">

                                <!-- Header (Always Visible) -->
                                <div class="flex-row justify-between w-full">
                                    <div class="flex-row gap-1">
                                        <%
                                            // Route through the ImageServlet ("/images/") if they have a custom picture
                                            // Otherwise, route to a default image inside your web assets folder
                                            String imgPath = (p.getPetImage() != null && !p.getPetImage().trim().isEmpty())
                                                    ? request.getContextPath() + "/images/" + p.getPetImage()
                                                    : request.getContextPath() + "/assets/images/default-pet.png";
                                        %>
                                        <div class="avatar-xl" style="width: 6rem; height: 6rem; background-image: url('<%= imgPath%>'); background-size: cover; background-position: center; border-radius: 50%;"></div>
                                        <div>
                                            <h3 class="list-item-title" style="margin:0;"><%= p.getName()%></h3>
                                        </div>
                                    </div>
                                    <span class="material-symbols-outlined text-muted" id="icon-<%= p.getPetId()%>">expand_more</span>
                                </div>

                                <!-- Dropdown Details (Hidden) -->
                                <div id="details-<%= p.getPetId()%>" class="pet-details-pane" onclick="event.stopPropagation();">
                                    <div class="grid-2 mb-2">
                                        <div>
                                            <p class="text-xs font-bold text-muted uppercase">Type</p>
                                            <p class="text-sm font-bold text-main"><%= p.getType()%></p>
                                        </div>
                                        <div>
                                            <p class="text-xs font-bold text-muted uppercase">Breed</p>
                                            <p class="text-sm font-bold text-main"><%= p.getBreed()%></p>
                                        </div>
                                        <div>
                                            <p class="text-xs font-bold text-muted uppercase">Age</p>
                                            <p class="text-sm font-bold text-main"><%= p.getAge()%> years</p>
                                        </div>
                                    </div>

                                    <div class="mb-4">
                                        <p class="text-xs font-bold text-muted uppercase">Care Instructions</p>
                                        <p class="text-sm text-body" style="white-space: pre-wrap; word-break: break-word; overflow-wrap: break-word;"><%= careInstructions.isEmpty() ? "None provided." : careInstructions%></p>
                                    </div>

                                    <!-- Actions -->
                                    <div class="flex-row gap-2">
                                        <!-- UPDATE BUTTON: Using data-attributes -->
                                        <button type="button" class="btn btn-outline btn-sm btn-full"
                                                data-id="<%= p.getPetId()%>"
                                                data-name="<%= p.getName()%>"
                                                data-type="<%= p.getType()%>"
                                                data-breed="<%= p.getBreed()%>"
                                                data-age="<%= p.getAge()%>"
                                                data-care="<%= careInstructions%>"
                                                onclick="editPet(this)"> <!-- Pass 'this' button element -->
                                            <span class="material-symbols-outlined icon-sm">edit</span> Update
                                        </button>

                                        <!-- DELETE BUTTON -->
                                        <form action="<%= request.getContextPath()%>/pet" method="post" style="width: 100%; margin: 0;">
                                            <input type="hidden" name="action" value="delete">
                                            <input type="hidden" name="petId" value="<%= p.getPetId()%>">
                                            <button type="submit" class="btn btn-outline btn-sm btn-full" style="color: var(--color-danger); border-color: var(--color-danger);" onclick="return confirm('Are you sure you want to delete <%= p.getName()%>?');">
                                                <span class="material-symbols-outlined icon-sm">delete</span> Delete
                                            </button>
                                        </form>
                                    </div>
                                </div>
                            </div>
                            <% } %>
                            <% }%>
                        </div>
                    </div>

                    <!-- RIGHT COLUMN: Sticky Form -->
                    <div id="manage-pets-right" class="sticky-top">
                        <div class="card card-padding">
                            <div class="flex-row justify-between align-start mb-4">
                                <h2 id="formTitle" style="font-size: 1.25rem; font-weight: 800; color: var(--text-main); margin:0;">Add New Pet</h2>
                                <span class="material-symbols-outlined text-primary icon-lg">pets</span>
                            </div>

                            <form id="petForm" action="<%= request.getContextPath()%>/pet" method="post" enctype="multipart/form-data" class="flex-col gap-2">
                                <input type="hidden" id="formAction" name="action" value="add">
                                <input type="hidden" id="petId" name="petId" value="">

                                <div class="form-group-mb4">
                                    <label class="form-label">Profile Picture</label>
                                    <input class="form-control" type="file" id="petImage" name="petImage" accept="image/png, image/jpeg">
                                    <small class="text-muted" style="font-size: 0.75rem;">Leave blank to keep current picture.</small>
                                </div>

                                <div class="form-group-mb4">
                                    <label class="form-label">Pet Name</label>
                                    <input class="form-control" id="pet_name" name="name" placeholder="e.g. Bella" required/>
                                </div>

                                <div class="form-group-mb4">
                                    <label class="form-label">Pet Type</label>
                                    <select class="form-control" id="pet_type" name="type" required>
                                        <option value="Dog">Dog</option>
                                        <option value="Cat">Cat</option>
                                    </select>
                                </div>

                                <div class="grid-2">
                                    <div class="form-group">
                                        <label class="form-label">Breed</label>
                                        <input class="form-control" id="breed" name="breed" placeholder="e.g. Retriever" required/>
                                    </div>
                                    <div class="form-group">
                                        <label class="form-label">Age</label>
                                        <input class="form-control" id="age" name="age" type="number" placeholder="3" required/>
                                    </div>
                                </div>

                                <div class="form-group-mt4">
                                    <label class="form-label">Care Instructions</label>
                                    <textarea class="form-control" id="care" name="careInstructions" rows="3" placeholder="Allergies, habits, etc."></textarea>
                                </div>

                                <div class="flex-col gap-1 mt-2">
                                    <button id="btnSubmit" class="btn btn-primary btn-block" type="submit">Save Pet</button>
                                    <button id="cancelEdit" type="button" class="btn btn-outline btn-block" style="display:none;" onclick="resetForm()">Cancel Edit</button>
                                </div>
                            </form>
                        </div>
                    </div>

                </div>
            </main>

            <jsp:include page="footer.jsp" />
        </div>
    </body>
</html>