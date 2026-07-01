package controller;

import dao.AddressDAO;
import dao.UserDAO;
import model.Address;
import model.User;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;

@WebServlet("/ProfileServlet")
@MultipartConfig(fileSizeThreshold = 1024 * 1024 * 2, maxFileSize = 1024 * 1024 * 10, maxRequestSize = 1024 * 1024 * 50)
public class ProfileServlet extends HttpServlet {

    private UserDAO userDAO;
    private AddressDAO addressDAO;

    private static final String UPLOAD_DIR = "/home/s70735/uploads";
//    private static final String UPLOAD_DIR = "C:\\PITA\\PawStayUploads\\";
    private static final String GALLERY_DIR = UPLOAD_DIR + File.separator + "Gallery";
    private static final String PROOFS_DIR = UPLOAD_DIR + File.separator + "Proofs"; // For the shadow updates

    public void init() {
        userDAO = new UserDAO();
        addressDAO = new AddressDAO();

        new File(UPLOAD_DIR).mkdirs();
        new File(GALLERY_DIR).mkdirs();
        new File(PROOFS_DIR).mkdirs();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String action = request.getParameter("action");
        String redirectUrl = "manage_profile.jsp?error=invalid_action";

        try {
            if ("updateBasicInfo".equals(action)) {
                redirectUrl = handleBasicInfoUpdate(request, user);
            } else if ("updateServiceSettings".equals(action) && "SITTER".equals(user.getRole())) {
                redirectUrl = handleServiceSettingsUpdate(request, user);
            } else if ("updatePublicProfile".equals(action) && "SITTER".equals(user.getRole())) {
                handlePublicProfileUpdate(request, user);
                redirectUrl = "manage_profile.jsp?msg=updated";
            } else if ("deleteGalleryImage".equals(action) && "SITTER".equals(user.getRole())) {
                handleDeleteGalleryImage(request, response, user);
                return; // Method handles its own redirect
            }

            response.sendRedirect(redirectUrl);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/manage_profile.jsp?error=system_error");
        }
    }

    // ==========================================================
    // PHASE 1: CORE USER DETAILS & INTERCEPTED ADDRESS
    // ==========================================================
    private String handleBasicInfoUpdate(HttpServletRequest request, User user) throws Exception {
        user.setName(request.getParameter("name"));
        user.setPhoneNumber(request.getParameter("phone"));

        Part filePart = request.getPart("profileImage");
        if (filePart != null && filePart.getSize() > 0) {
            String fileName = "user_" + user.getUserId() + "_" + System.currentTimeMillis() + ".jpg";
            File file = new File(UPLOAD_DIR,fileName);
            try (InputStream input = filePart.getInputStream()) {
                Files.copy(input, file.toPath(), StandardCopyOption.REPLACE_EXISTING);
                user.setProfileImage(fileName);
            }
        }
        userDAO.updateUserProfile(user);

        String newUnit = request.getParameter("unitNo") != null ? request.getParameter("unitNo") : "";
        String newStreet = request.getParameter("streetName") != null ? request.getParameter("streetName") : "";
        String newCity = request.getParameter("city") != null ? request.getParameter("city") : "";
        String newState = request.getParameter("state") != null ? request.getParameter("state") : "";
        String newZip = request.getParameter("zipCode") != null ? request.getParameter("zipCode") : "";

        Address oldAddr = addressDAO.getAddressByUserId(user.getUserId());
        boolean addressChanged = false;

        String oldUnit = "";
        String oldStreet = "";
        String oldCity = "";
        String oldState = "";
        String oldZip = "";

        if (oldAddr == null) {
            addressChanged = true;
        } else {
            oldUnit = oldAddr.getUnitNo() != null ? oldAddr.getUnitNo() : "";
            oldStreet = oldAddr.getStreet() != null ? oldAddr.getStreet() : "";
            oldCity = oldAddr.getCity() != null ? oldAddr.getCity() : "";
            oldState = oldAddr.getState() != null ? oldAddr.getState() : "";
            oldZip = oldAddr.getZipCode() != null ? oldAddr.getZipCode() : "";

            if (!newUnit.equals(oldUnit) || !newStreet.equals(oldStreet)
                    || !newCity.equals(oldCity) || !newState.equals(oldState) || !newZip.equals(oldZip)) {
                addressChanged = true;
            }
        }

        // FIX: Owners get instant updates. Sitters get Shadow Updates.
        if (addressChanged) {
            if ("SITTER".equals(user.getRole())) {
                String proofs = processUpdateProofs(request, user);
                if (proofs.isEmpty()) {
                    return "manage_profile.jsp?error=missing_proofs";
                }

                // Pack OLD and NEW data into the JSON
                String json = String.format("{\"type\":\"ADDRESS\", \"new_unitNo\":\"%s\", \"old_unitNo\":\"%s\", \"new_street\":\"%s\", \"old_street\":\"%s\", \"new_city\":\"%s\", \"old_city\":\"%s\", \"new_state\":\"%s\", \"old_state\":\"%s\", \"new_zipCode\":\"%s\", \"old_zipCode\":\"%s\"}",
                        newUnit.replace("\"", "\\\""), oldUnit.replace("\"", "\\\""),
                        newStreet.replace("\"", "\\\""), oldStreet.replace("\"", "\\\""),
                        newCity.replace("\"", "\\\""), oldCity.replace("\"", "\\\""),
                        newState.replace("\"", "\\\""), oldState.replace("\"", "\\\""),
                        newZip.replace("\"", "\\\""), oldZip.replace("\"", "\\\""));

                userDAO.createUpdateRequest(user.getUserId(), "ADDRESS", json, proofs);
                return "manage_profile.jsp?msg=update_requested";
            } else {
                // Instantly save Owner's Address
                double[] coords = util.GeocodingUtil.getExactCoordinates(newStreet, newCity, newState, newZip);
                Address addr = new Address();
                addr.setUserId(user.getUserId());
                addr.setUnitNo(newUnit);
                addr.setStreet(newStreet);
                addr.setCity(newCity);
                addr.setState(newState);
                addr.setZipCode(newZip);
                if (coords != null) {
                    addr.setLatitude(coords[0]);
                    addr.setLongitude(coords[1]);
                }
                addressDAO.saveOrUpdateAddress(addr);
            }
        }
        return "manage_profile.jsp?msg=updated";
    }

    // ==========================================================
    // PHASE 2: INTERCEPTED CAPACITIES
    // ==========================================================
    private String handleServiceSettingsUpdate(HttpServletRequest request, User user) throws Exception {
        String acceptedPets = request.getParameter("acceptedPets");

        String maxHomeStr = request.getParameter("maxHomeCapacity");
        String maxWalkStr = request.getParameter("maxWalkingCapacity");
        int newHome = (maxHomeStr != null && !maxHomeStr.isEmpty()) ? Integer.parseInt(maxHomeStr) : 1;
        int newWalk = (maxWalkStr != null && !maxWalkStr.isEmpty()) ? Integer.parseInt(maxWalkStr) : 1;

        int[] currentCaps = userDAO.getSitterCapacities(user.getUserId());
        boolean capacityChanged = (newHome != currentCaps[0] || newWalk != currentCaps[1]);

        if (capacityChanged) {
            String proofs = processUpdateProofs(request, user);
            if (proofs.isEmpty()) {
                userDAO.updateSitterGlobalSettings(user.getUserId(), acceptedPets, currentCaps[0], currentCaps[1]);
                return "manage_profile.jsp?error=missing_proofs";
            }
            userDAO.updateSitterGlobalSettings(user.getUserId(), acceptedPets, currentCaps[0], currentCaps[1]);

            // Pack OLD and NEW data into the JSON
            String json = String.format("{\"type\":\"CAPACITY\", \"new_home\":%d, \"old_home\":%d, \"new_walk\":%d, \"old_walk\":%d}",
                    newHome, currentCaps[0], newWalk, currentCaps[1]);
            userDAO.createUpdateRequest(user.getUserId(), "CAPACITY", json, proofs);

            return "manage_profile.jsp?msg=update_requested";
        } else {
            userDAO.updateSitterGlobalSettings(user.getUserId(), acceptedPets, newHome, newWalk);
            return "manage_profile.jsp?msg=updated";
        }
    }

    // ==========================================================
    // HELPER: PROCESS NEW PROOF UPLOADS
    // ==========================================================
    private String processUpdateProofs(HttpServletRequest request, User user) {
        StringBuilder imageNames = new StringBuilder();
        int count = 0;
        try {
            for (Part part : request.getParts()) {
                if ("updateProofs".equals(part.getName()) && part.getSize() > 0) {
                    String uniqueFileName = user.getUserId() + "_update_" + System.currentTimeMillis() + "_" + count + ".jpg";
                    File file = new File(PROOFS_DIR, uniqueFileName);
                    try (InputStream input = part.getInputStream()) {
                        Files.copy(input, file.toPath(), StandardCopyOption.REPLACE_EXISTING);
                        if (imageNames.length() > 0) {
                            imageNames.append(",");
                        }
                        imageNames.append(uniqueFileName);
                        count++;
                    }
                }
            }
        } catch (Exception e) {
            System.out.println("Failed to parse update proofs.");
        }
        return imageNames.toString();
    }

    // ==========================================================
    // PHASE 3 & 4: PUBLIC PROFILE (Same as before)
    // ==========================================================
    private void handlePublicProfileUpdate(HttpServletRequest request, User user) throws IOException, ServletException {
        String bio = request.getParameter("bio");
        String[] skillsArray = request.getParameterValues("skills");
        String skillsString = (skillsArray != null) ? String.join(",", skillsArray) : "";

        String existingGallery = userDAO.getPublicGalleryImages(user.getUserId());
        int currentImageCount = existingGallery.isEmpty() ? 0 : existingGallery.split(",").length;

        StringBuilder galleryImages = new StringBuilder(existingGallery);
        int imgAdded = 0;

        for (Part part : request.getParts()) {
            if ("galleryUpload".equals(part.getName()) && part.getSize() > 0) {
                if ((currentImageCount + imgAdded) >= 11) {
                    break;
                }

                String uniqueFileName = user.getUserId() + "_gallery_" + System.currentTimeMillis() + "_" + imgAdded + ".jpg";
                File file = new File(GALLERY_DIR,uniqueFileName);

                try (InputStream input = part.getInputStream()) {
                    Files.copy(input, file.toPath(), StandardCopyOption.REPLACE_EXISTING);
                    if (galleryImages.length() > 0) {
                        galleryImages.append(",");
                    }
                    galleryImages.append(uniqueFileName);
                    imgAdded++;
                } catch (Exception e) {
                }
            }
        }
        userDAO.savePublicProfile(user.getUserId(), bio, skillsString, galleryImages.toString());
    }

    private void handleDeleteGalleryImage(HttpServletRequest request, HttpServletResponse response, User user) throws IOException {
        String targetImage = request.getParameter("imageName");
        if (targetImage == null || targetImage.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/manage_profile.jsp?error=invalid_image");
            return;
        }

        File physicalFile = new File(GALLERY_DIR,targetImage);
        if (physicalFile.exists()) {
            physicalFile.delete();
        }

        String currentGallery = userDAO.getPublicGalleryImages(user.getUserId());
        if (currentGallery != null && !currentGallery.isEmpty()) {
            String[] images = currentGallery.split(",");
            StringBuilder newGallery = new StringBuilder();

            for (String img : images) {
                if (!img.trim().equals(targetImage.trim()) && !img.trim().isEmpty()) {
                    if (newGallery.length() > 0) {
                        newGallery.append(",");
                    }
                    newGallery.append(img.trim());
                }
            }
            userDAO.updatePublicGalleryImages(user.getUserId(), newGallery.toString());
        }
        response.sendRedirect(request.getContextPath() + "/manage_profile.jsp?msg=image_deleted");
    }
}
