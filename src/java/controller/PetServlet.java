package controller;

import dao.PetDAO;
import model.Pet;
import model.User;
import java.io.File;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;

@WebServlet("/pet")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024 * 1, // 1 MB
        maxFileSize = 1024 * 1024 * 5, // 5 MB
        maxRequestSize = 1024 * 1024 * 10 // 10 MB
)
public class PetServlet extends HttpServlet {

    private PetDAO petDAO;
    private static final String UPLOAD_DIR = "Pets Profile";

    public void init() {
        petDAO = new PetDAO();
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

        // ==========================================
        // PERSISTENT STORAGE ARCHITECTURE
        // ==========================================
//        String baseUploadPath = "C:\\PITA\\PawStayUploads";
        String baseUploadPath = "/home/s70735/uploads";
        String uploadFilePath = baseUploadPath + File.separator + "Pets Profile";

        File fileSaveDir = new File(uploadFilePath);
        if (!fileSaveDir.exists()) {
            fileSaveDir.mkdirs();
        }

        if ("add".equals(action)) {
            String name = request.getParameter("name");
            String type = request.getParameter("type");
            String breed = request.getParameter("breed");
            int age = Integer.parseInt(request.getParameter("age"));
            String care = request.getParameter("careInstructions");

            Pet newPet = new Pet(user.getUserId(), name, breed, age, care, type);

            // Handle File Upload
            Part filePart = request.getPart("petImage");
            if (filePart != null && filePart.getSize() > 0) {
                // Secure filename
                String fileName = "pet_" + System.currentTimeMillis() + "_" + filePart.getSubmittedFileName().replaceAll("[^a-zA-Z0-9\\.\\-]", "_");

                // Write to C:\PITA\PawStayUploads\PetsProfile
                filePart.write(uploadFilePath + File.separator + fileName);

                // Save ONLY the relative path to DB for ImageServlet (e.g. "PetsProfile/pet_123.jpg")
                newPet.setPetImage("Pets Profile/" + fileName);
            }

            petDAO.addPet(newPet);

        } else if ("update".equals(action)) {
            int petId = Integer.parseInt(request.getParameter("petId"));
            String name = request.getParameter("name");
            String type = request.getParameter("type");
            String breed = request.getParameter("breed");
            int age = Integer.parseInt(request.getParameter("age"));
            String care = request.getParameter("careInstructions");

            Pet pet = new Pet(user.getUserId(), name, breed, age, care, type);
            pet.setPetId(petId);

            // 1. Get old image path from DB (e.g. "PetsProfile/old_pet.jpg")
            String oldImagePath = petDAO.getPetImagePath(petId);
            pet.setPetImage(oldImagePath);

            // 2. Handle File Upload & Replacement
            Part filePart = request.getPart("petImage");
            if (filePart != null && filePart.getSize() > 0) {

                // Delete old file from C: drive
                if (oldImagePath != null && !oldImagePath.isEmpty()) {
                    File oldFile = new File(baseUploadPath + File.separator + oldImagePath.replace("/", "\\"));
                    if (oldFile.exists()) {
                        oldFile.delete();
                    }
                }

                // Save new file
                String fileName = "pet_" + petId + "_" + System.currentTimeMillis() + ".jpg";
                filePart.write(uploadFilePath + File.separator + fileName);

                // Update DB with new relative path
                pet.setPetImage("Pets Profile/" + fileName);
            }

            petDAO.updatePet(pet);

        } else if ("delete".equals(action)) {
            int petId = Integer.parseInt(request.getParameter("petId"));

            // Delete physical file from C: drive before deleting record
            String oldImagePath = petDAO.getPetImagePath(petId);
            if (oldImagePath != null && !oldImagePath.isEmpty()) {
                File oldFile = new File(baseUploadPath + File.separator + oldImagePath.replace("/", "\\"));
                if (oldFile.exists()) {
                    oldFile.delete();
                }
            }

            petDAO.deletePet(petId);
        }

        response.sendRedirect(request.getContextPath() + "/manage_pets.jsp");
    }
}
