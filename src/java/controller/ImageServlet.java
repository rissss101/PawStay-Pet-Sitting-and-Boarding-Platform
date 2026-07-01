package controller;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/images/*")
public class ImageServlet extends HttpServlet {

    // Must match the folder in ProfileServlet!
//    private static final String UPLOAD_DIR = "C:\\PITA\\PawStayUploads\\";
    private static final String UPLOAD_DIR = "/home/s70735/uploads/";

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Get the requested filename from the URL
        String filename = request.getPathInfo().substring(1);
        File file = new File(UPLOAD_DIR, filename);

        if (file.exists()) {
            // Set the correct content type (e.g., image/jpeg)
            response.setContentType(getServletContext().getMimeType(filename));
            response.setContentLength((int) file.length());

            // Stream the image file to the browser
            Files.copy(file.toPath(), response.getOutputStream());
        } else {
            // If the user doesn't have an image, send a 404
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }
}
