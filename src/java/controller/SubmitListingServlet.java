package controller;

import dao.serviceListingDAO;
import model.serviceListing;
import model.User;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;
import java.io.File;
import java.io.IOException;
import java.nio.file.Paths;
import org.json.JSONObject;

@WebServlet("/SubmitListingServlet")
@MultipartConfig(fileSizeThreshold = 1024 * 1024 * 2, // 2MB
        maxFileSize = 1024 * 1024 * 10, // 10MB
        maxRequestSize = 1024 * 1024 * 50)   // 50MB
public class SubmitListingServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {

        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null || !"SITTER".equals(user.getRole())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String bio = request.getParameter("bio");
        String services = request.getParameter("services");
        String priceStr = request.getParameter("pricePerDay");

        double pricePerDay = 0.0;
        try {
            if (priceStr != null && !priceStr.isEmpty()) {
                pricePerDay = Double.parseDouble(priceStr);
            }
        } catch (NumberFormatException e) {
            e.printStackTrace();
        }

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
        // IMAGE SERVLET UPLOAD ARCHITECTURE
        // ==========================================
        String dbFilePath = null;
        Part filePart = request.getPart("serviceImage");

        if (filePart != null && filePart.getSize() > 0) {
            String fileName = Paths.get(filePart.getSubmittedFileName()).getFileName().toString();
            String safeFileName = user.getUserId() + "_" + System.currentTimeMillis() + "_" + fileName;

            // 1. Write to the specific sub-folder inside your main uploads directory
            String uploadPath = "/home/s70735/uploads/ServiceCover";
//            String uploadPath = "C:\\PITA\\PawStayUploads\\ServiceCover";
            File uploadDir = new File(uploadPath);
            if (!uploadDir.exists()) {
                uploadDir.mkdirs();
            }

            filePart.write(uploadPath + File.separator + safeFileName);

            // 2. Save ONLY the sub-folder and filename to the database!
            // Example: "ServiceCover/1_170123_dog.jpg"
            dbFilePath = "ServiceCover/" + safeFileName;
        }

        serviceListing listing = new serviceListing();
        listing.setSitterId(user.getUserId());
        listing.setBio(bio);
        listing.setServices("[\"" + services + "\"]");
        listing.setPricePerDay(pricePerDay);
        listing.setServiceDetails(detailsJson.toString());
        listing.setStatus("Pending");
        listing.setServiceImage(dbFilePath); // Inject image path

        serviceListingDAO dao = new serviceListingDAO();
        boolean isSuccess = dao.saveListing(listing);

        if (isSuccess) {
            session.setAttribute("toastMessage", "Listing submitted successfully! Awaiting coordinator review.");
            session.setAttribute("toastType", "success");
            response.sendRedirect(request.getContextPath() + "/ViewListings.jsp?msg=success");
        } else {
            request.setAttribute("errorMessage", "System error: Unable to submit listing. Please try again.");
            request.getRequestDispatcher("/ViewListings.jsp").forward(request, response);
        }
    }
}
