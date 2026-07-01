<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ page import="dao.serviceListingDAO" %>
<%@ page import="model.serviceListing" %>
<%@ page import="java.util.List" %>

<!DOCTYPE html>
<html>
<head>
    <title>Location Engine Test</title>
    <style>
        body { font-family: Arial, sans-serif; padding: 20px; }
        .card { border: 1px solid #ccc; padding: 15px; margin-bottom: 10px; border-radius: 8px; background: #f9f9f9; }
        .success { color: green; font-weight: bold; }
        .error { color: red; font-weight: bold; }
    </style>
</head>
<body>

    <h1>Testing the Haversine Location Engine 🌍</h1>
    
    <%
        // 1. Hardcode our "Pet Owner" location (Kuala Lumpur)
        double testLat = 4.593781;
        double testLng = 101.076152;
        int testRadiusKm = 15;
    %>

    <p><strong>Testing Parameters:</strong></p>
    <ul>
        <li>Owner Latitude: <%= testLat %></li>
        <li>Owner Longitude: <%= testLng %></li>
        <li>Searching Radius: <%= testRadiusKm %> km</li>
    </ul>
    
    <hr>
    
    <h2>Results:</h2>

    <%
        try {
            // 2. Call our new DAO method
            serviceListingDAO dao = new serviceListingDAO();
            List<serviceListing> results = dao.getNearbySitters(testLat, testLng, testRadiusKm);

            if (results == null || results.isEmpty()) {
    %>
                <p class="error">No sitters found! Try increasing the radius or check if your sitters have coordinates in the database.</p>
    <%
            } else {
                out.println("<p class='success'>Found " + results.size() + " sitters nearby!</p>");
                
                // 3. Loop through and print out the math!
                for (serviceListing sitter : results) {
    %>
                    <div class="card">
                        <h3 style="margin-top: 0;">Sitter ID: <%= sitter.getSitterId() %></h3>
                        <p><strong>Services:</strong> <%= sitter.getServices() %></p>
                        
                        <p style="font-size: 1.2rem; color: #0284c7; font-weight: bold;">
                            📍 Exactly <%= sitter.getDistance() %> km away!
                        </p>
                    </div>
    <%
                }
            }
        } catch (Exception e) {
            out.println("<p class='error'>Java Error: " + e.getMessage() + "</p>");
            e.printStackTrace();
        }
    %>

</body>
</html>