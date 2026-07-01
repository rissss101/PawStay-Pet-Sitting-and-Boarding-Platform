package controller;

import dao.serviceListingDAO;
import java.io.File;
import java.io.IOException;
import java.nio.file.Paths;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.Part;
import model.User;
import model.serviceListing;
import org.json.JSONObject;

@WebServlet(name = "UpdateListingServlet", urlPatterns = {"/UpdateListingServlet"})
@MultipartConfig(fileSizeThreshold = 1024 * 1024 * 2, maxFileSize = 1024 * 1024 * 10, maxRequestSize = 1024 * 1024 * 50)
public class UpdateListingServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {

        User user = (User) request.getSession().getAttribute("user");
        String listingIdStr = request.getParameter("listingId");
        String services = request.getParameter("services");
        String bio = request.getParameter("bio");
        double pricePerDay = Double.parseDouble(request.getParameter("pricePerDay"));

        JSONObject detailsJson = new JSONObject();
        if ("Boarding".equalsIgnoreCase(services) || "Pet Daycare".equalsIgnoreCase(services)) {
            detailsJson.put("yardType", request.getParameter("yardType"));
            detailsJson.put("furnitureAllowed", request.getParameter("furnitureAllowed"));
        } else if ("Dog Walking".equalsIgnoreCase(services)) {
            detailsJson.put("walkDuration", request.getParameter("walkDuration"));
            detailsJson.put("walkEnvironment", request.getParameter("walkEnvironment"));
        } else if ("House Sitting".equalsIgnoreCase(services)) {
            detailsJson.put("maxTimeAway", request.getParameter("maxTimeAway"));
            detailsJson.put("minHours", request.getParameter("minHours"));
            detailsJson.put("extraHourlyRate", request.getParameter("extraHourlyRate"));
        } else if ("Grooming".equalsIgnoreCase(services)) {
            detailsJson.put("maxGroomingSize", request.getParameter("maxGroomingSize"));
            detailsJson.put("groomingExtras", request.getParameter("groomingExtras"));
        }

        // ==========================================
        // IMAGE SERVLET UPLOAD & CLEANUP ARCHITECTURE
        // ==========================================
        serviceListingDAO dao = new serviceListingDAO();
        serviceListing oldListing = dao.getListingById(Integer.parseInt(listingIdStr));

        // FIXED: Default to the existing image. Prevents overwriting with NULL!
        String dbFilePath = (oldListing != null) ? oldListing.getServiceImage() : null;

        Part filePart = request.getPart("serviceImage");

        if (filePart != null && filePart.getSize() > 0) {

            // 1. DELETE THE OLD ORPHANED FILE
            if (oldListing != null && oldListing.getServiceImage() != null) {
                String oldDbPath = oldListing.getServiceImage();

                // CRITICAL: Ensure we never accidentally delete the default placeholder!
                if (!oldDbPath.contains("default_service.png")) {
                    // Reconstruct the absolute path on the Linux drive
                    File oldFile = new File("/home/s70735/uploads/", oldDbPath.replace("\\", "/"));
//                  File oldFile = new File("C:\\PITA\\PawStayUploads\\" + oldDbPath.replace("/", "\\"));

                    if (oldFile.exists()) {
                        boolean deleted = oldFile.delete();
                        System.out.println("STORAGE CLEANUP: Deleted old cover image -> " + deleted);
                    }
                }
            }

            // 2. SAVE THE NEW FILE (LINUX SAFE METHOD)
            // FIXED: Removed filePart.getSubmittedFileName() to match ProfileServlet exactly. 
            // Older Servlet versions will crash with a 500 error if you call getSubmittedFileName()!
            String safeFileName = "cover_" + user.getUserId() + "_" + System.currentTimeMillis() + ".jpg";

            String uploadPath = "/home/s70735/uploads/ServiceCover";
//          String uploadPath = "C:\\PITA\\PawStayUploads\\ServiceCover";
            File uploadDir = new File(uploadPath);
            if (!uploadDir.exists()) {
                uploadDir.mkdirs();
            }

            // FIXED: Replaced filePart.write() with Files.copy(). 
            // Tomcat's write() method often crashes on Linux absolute paths. Files.copy is 100% reliable.
            File newImageFile = new File(uploadDir, safeFileName);
            try (java.io.InputStream input = filePart.getInputStream()) {
                java.nio.file.Files.copy(input, newImageFile.toPath(), java.nio.file.StandardCopyOption.REPLACE_EXISTING);
            }

            // 3. SET THE NEW DB PATH
            dbFilePath = "ServiceCover/" + safeFileName;
        }

        serviceListing listing = new serviceListing();
        listing.setListingId(Integer.parseInt(listingIdStr));
        listing.setBio(bio);
        listing.setPricePerDay(pricePerDay);
        listing.setServiceDetails(detailsJson.toString());

        // This now holds either the NEW image path, or the OLD image path!
        listing.setServiceImage(dbFilePath);

        // Note: dao is already initialized at the top now
        boolean isUpdated = dao.updateListing(listing);

        if (isUpdated) {
            response.sendRedirect(request.getContextPath() + "/ViewListings.jsp?update=success");
        } else {
            response.sendRedirect(request.getContextPath() + "/EditListing.jsp?listingId=" + listingIdStr + "&error=updateFailed");
        }
    }
}
