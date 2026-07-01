package controller;

import dao.CoordinatorDAO;
import dao.AddressDAO;
import model.Address;
import model.SitterUpdateRequest;
import model.User;
import util.DBConnection;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.util.List;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/ShadowUpdates")
public class ShadowUpdateServlet extends HttpServlet {

    private CoordinatorDAO adminDAO;
    private AddressDAO addressDAO;

    @Override
    public void init() {
        adminDAO = new CoordinatorDAO();
        addressDAO = new AddressDAO();
    }

    // ==========================================
    // GET: Loads the UI Page
    // ==========================================
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null || !"COORDINATOR".equals(user.getRole())) {
            response.sendRedirect(request.getContextPath() +"/login.jsp");
            return;
        }

        List<SitterUpdateRequest> pendingUpdates = adminDAO.getPendingUpdates();
        request.setAttribute("pendingUpdates", pendingUpdates);
        request.getRequestDispatcher("/CoordinatorProfileUpdates.jsp").forward(request, response);
    }

    // ==========================================
    // POST: Handles Approve/Reject
    // ==========================================
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String action = request.getParameter("action");
        String requestIdStr = request.getParameter("requestId");

        if (action == null || requestIdStr == null) {
            response.sendRedirect(request.getContextPath() + "/ShadowUpdates?error=missing_data");
            return;
        }

        int requestId = Integer.parseInt(requestIdStr);

        try {
            if ("reject".equals(action)) {
                // Just mark it rejected, leave the live profile alone.
                adminDAO.updateRequestStatus(requestId, "Rejected");

            } else if ("approve".equals(action)) {
                SitterUpdateRequest updateReq = adminDAO.getUpdateRequestById(requestId);

                if (updateReq != null) {
                    String json = updateReq.getRequestedChanges();
                    String type = extractJsonString(json, "type");

                    if ("ADDRESS".equals(type)) {
                        // 1. Parse JSON safely using the "new_" keys
                        String unitNo = extractJsonString(json, "new_unitNo");
                        String street = extractJsonString(json, "new_street");
                        String city = extractJsonString(json, "new_city");
                        String state = extractJsonString(json, "new_state");
                        String zipCode = extractJsonString(json, "new_zipCode");

                        // 2. Fetch Coordinates
                        double[] coords = util.GeocodingUtil.getExactCoordinates(street, city, state, zipCode);

                        // 3. Update Address Table
                        Address addr = new Address();
                        addr.setUserId(updateReq.getSitterId());
                        addr.setUnitNo(unitNo);
                        addr.setStreet(street);
                        addr.setCity(city);
                        addr.setState(state);
                        addr.setZipCode(zipCode);
                        if (coords != null) {
                            addr.setLatitude(coords[0]);
                            addr.setLongitude(coords[1]);
                        }
                        addressDAO.saveOrUpdateAddress(addr);

                    } else if ("CAPACITY".equals(type)) {
                        // 1. Parse JSON using the "new_" keys
                        int homeCap = extractJsonInt(json, "new_home");
                        int walkCap = extractJsonInt(json, "new_walk");

                        // 2. Update Sitter Details Table
                        String sql = "UPDATE sitter_details SET maxHomeCapacity = ?, maxWalkingCapacity = ? WHERE sitterId = ?";
                        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {
                            pstmt.setInt(1, homeCap);
                            pstmt.setInt(2, walkCap);
                            pstmt.setInt(3, updateReq.getSitterId());
                            pstmt.executeUpdate();
                        }
                    }

                    // 4. Update the newly verified Environment Proofs for BOTH Address and Capacity changes
                    if (updateReq.getSupportingProofs() != null && !updateReq.getSupportingProofs().isEmpty()) {
                        String sql = "UPDATE sitter_details SET environmentProofImage = ? WHERE sitterId = ?";
                        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {
                            pstmt.setString(1, updateReq.getSupportingProofs());
                            pstmt.setInt(2, updateReq.getSitterId());
                            pstmt.executeUpdate();
                        }
                    }

                    // 5. Mark as Approved
                    adminDAO.updateRequestStatus(requestId, "Approved");
                }
            }

            response.sendRedirect(request.getContextPath() + "/ShadowUpdates?msg=success");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/ShadowUpdates?error=system_error");
        }
    }

    // ==========================================================
    // HELPER METHODS: Lightweight Native JSON Parsing
    // ==========================================================
    private String extractJsonString(String json, String key) {
        String pattern = "\"" + key + "\":\"(.*?)\"";
        Matcher m = Pattern.compile(pattern).matcher(json);
        if (m.find()) {
            return m.group(1).replace("\\\"", "\"");
        }
        return "";
    }

    private int extractJsonInt(String json, String key) {
        String pattern = "\"" + key + "\":(\\d+)";
        Matcher m = Pattern.compile(pattern).matcher(json);
        if (m.find()) {
            return Integer.parseInt(m.group(1));
        }
        return 0;
    }
}
