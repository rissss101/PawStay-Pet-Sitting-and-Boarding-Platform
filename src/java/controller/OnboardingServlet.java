package controller;

import model.User;
import model.Address;
import dao.AddressDAO;
import dao.UserDAO;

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
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;

@MultipartConfig(
        location = "/home/s70735/uploads/Temp",
//        location = "C:\\PITA\\PawStayUploads\\Temp",
        fileSizeThreshold = 1024 * 1024 * 2,
        maxFileSize = 1024 * 1024 * 10,
        maxRequestSize = 1024 * 1024 * 50
)
@WebServlet("/OnboardingServlet")
public class OnboardingServlet extends HttpServlet {

    private static final String UPLOAD_DIR = "/home/s70735/upload/Proofs/";
//    private static final String UPLOAD_DIR = "C:\\PITA\\PawStayUploads\\Temp";
    private UserDAO userDAO;
    private AddressDAO addressDAO;

    @Override
    public void init() {
        File uploadDir = new File(UPLOAD_DIR);
        if (!uploadDir.exists()) uploadDir.mkdirs();
        
        userDAO = new UserDAO();
        addressDAO = new AddressDAO();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        try {
            // 1. PARAMETER PARSING
            String icNumber = request.getParameter("icNumber");
            String emergencyContact = request.getParameter("emergencyContact");
            
            String unitNo = request.getParameter("unitNo");
            String streetName = request.getParameter("streetName");
            String city = request.getParameter("city");
            String state = request.getParameter("state");
            String zipCode = request.getParameter("zipCode");
            
            String rawPets = request.getParameter("acceptedPets");
            String acceptedPets = (rawPets != null && (rawPets.equals("Cats Only") || rawPets.equals("Dogs Only") || rawPets.equals("Both"))) ? rawPets : "Both";

            int tncAccepted = request.getParameter("tncAccepted") != null ? 1 : 0;
            int homeCap = 1;
            int walkCap = 1;

            try {
                if (request.getParameter("maxHomeCapacity") != null) homeCap = Integer.parseInt(request.getParameter("maxHomeCapacity"));
                if (request.getParameter("maxWalkingCapacity") != null) walkCap = Integer.parseInt(request.getParameter("maxWalkingCapacity"));
            } catch (NumberFormatException ignored) {}

            // 2. IMAGE PROCESSING
            StringBuilder imageNames = new StringBuilder();
            int newFileCount = 0;
            boolean uploadedNewImages = false;

            for (Part part : request.getParts()) {
                if ("proofImages".equals(part.getName()) && part.getSize() > 0 && part.getSubmittedFileName() != null && !part.getSubmittedFileName().isEmpty()) {
                    uploadedNewImages = true;
                    String uniqueFileName = user.getUserId() + "_proof_" + System.currentTimeMillis() + "_" + newFileCount + ".jpg";
                    File file = new File(UPLOAD_DIR + uniqueFileName);

                    try (java.io.InputStream input = part.getInputStream()) {
                        Files.copy(input, file.toPath(), StandardCopyOption.REPLACE_EXISTING);
                        if (imageNames.length() > 0) imageNames.append(",");
                        imageNames.append(uniqueFileName);
                        newFileCount++;
                    } catch (Exception e) {
                        System.out.println("FAILED TO COPY IMAGE: " + uniqueFileName);
                    }
                }
            }

            String finalImageString = imageNames.toString();

            // 3. DATABASE UPDATES (Using DAOs!)
            if (!uploadedNewImages) {
                // Fetch old images using DAO
                String oldProofs = userDAO.getEnvironmentProofs(user.getUserId());
                if (!oldProofs.isEmpty()) {
                    finalImageString = oldProofs;
                    newFileCount = oldProofs.split(",").length;
                }
            }

            if (newFileCount < 2 || newFileCount > 5) {
                session.setAttribute("errorMsg", "You must provide between 2 and 5 environment proof images.");
                response.sendRedirect(request.getContextPath() + "/SitterOnboarding.jsp");
                return;
            }

            // Save Sitter Details using DAO
            userDAO.saveSitterOnboardingDetails(user.getUserId(), icNumber, emergencyContact, tncAccepted, acceptedPets, homeCap, walkCap, finalImageString);
            
            // Save Address using DAO
            double[] coords = util.GeocodingUtil.getExactCoordinates(streetName, city, state, zipCode);
            Address addr = new Address();
            addr.setUserId(user.getUserId());
            addr.setUnitNo(unitNo);
            addr.setStreet(streetName);
            addr.setCity(city);
            addr.setState(state);
            addr.setZipCode(zipCode);

            if (coords != null) {
                addr.setLatitude(coords[0]);
                addr.setLongitude(coords[1]);
            }
            addressDAO.saveOrUpdateAddress(addr);

            response.sendRedirect(request.getContextPath() + "/ViewListings.jsp?msg=application_pending");

        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("errorMsg", "A system error occurred while processing your application. Please try again.");
            response.sendRedirect(request.getContextPath() + "/SitterOnboarding.jsp");
        }
    }
}