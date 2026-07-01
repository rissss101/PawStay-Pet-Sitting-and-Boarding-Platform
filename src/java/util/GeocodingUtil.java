package util;

import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLEncoder;

public class GeocodingUtil {

    /**
     * Converts a string address into coordinates using OpenStreetMap
     * (Nominatim).
     *
     * @return double[] where index 0 is Latitude, and index 1 is Longitude.
     * Returns null if it fails.
     */
    public static double[] getCoordinates(String fullAddress) {
        try {
            // 1. Format the address for the URL so it's safe for the web
            String encodedAddress = URLEncoder.encode(fullAddress, "UTF-8");

            // OpenStreetMap Nominatim endpoint
            String urlString = "https://nominatim.openstreetmap.org/search?q=" + encodedAddress + "&format=json&limit=1";

            // 2. Open the connection
            URL url = new URL(urlString);
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("GET");

            // CRITICAL: This acts as your "API Key". If you remove this, OSM will block you!
            conn.setRequestProperty("User-Agent", "PawStayApp/1.0 (Contact: your_email@pawstay.com)");

            // 3. Read the JSON response
            BufferedReader reader = new BufferedReader(new InputStreamReader(conn.getInputStream()));
            StringBuilder response = new StringBuilder();
            String line;
            while ((line = reader.readLine()) != null) {
                response.append(line);
            }
            reader.close();

            String jsonResponse = response.toString();

            // 4. Extract Lat and Lon from the JSON String
            if (jsonResponse.length() > 5 && jsonResponse.contains("\"lat\"") && jsonResponse.contains("\"lon\"")) {

                int latIndex = jsonResponse.indexOf("\"lat\":\"");
                int lonIndex = jsonResponse.indexOf("\"lon\":\"");

                // Extract the numbers between the quotes
                String latString = jsonResponse.substring(latIndex + 7, jsonResponse.indexOf("\"", latIndex + 7));
                String lonString = jsonResponse.substring(lonIndex + 7, jsonResponse.indexOf("\"", lonIndex + 7));

                return new double[]{Double.parseDouble(latString), Double.parseDouble(lonString)};
            }
        } catch (Exception e) {
            System.out.println("OpenStreetMap Geocoding Error: " + e.getMessage());
            e.printStackTrace();
        }
        return null; // Return null if it couldn't find the address
    }

    // NEW: Structured Geocoding for pinpoint accuracy
    public static double[] getExactCoordinates(String street, String city, String state, String zipCode) {
        try {
            // Build a structured URL instead of a generic "q=" search
            StringBuilder urlStr = new StringBuilder("https://nominatim.openstreetmap.org/search?format=json");

            // Append only what exists, perfectly encoded for web
            if (street != null && !street.trim().isEmpty()) {
                // Tip: Replace common Malaysian abbreviations for better OSM hits!
                String cleanStreet = street.replace("Jln", "Jalan").replace("No ", "");
                urlStr.append("&street=").append(URLEncoder.encode(cleanStreet, "UTF-8"));
            }
            if (city != null && !city.trim().isEmpty()) {
                urlStr.append("&city=").append(URLEncoder.encode(city.trim(), "UTF-8"));
            }
            if (state != null && !state.trim().isEmpty()) {
                urlStr.append("&state=").append(URLEncoder.encode(state.trim(), "UTF-8"));
            }
            if (zipCode != null && !zipCode.trim().isEmpty()) {
                urlStr.append("&postalcode=").append(URLEncoder.encode(zipCode.trim(), "UTF-8"));
            }

            URL url = new URL(urlStr.toString());
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("GET");

            // CRITICAL: OSM blocks generic Java requests. Pretend to be a browser!
            conn.setRequestProperty("User-Agent", "PawStay-FYP-App/1.0");

            BufferedReader reader = new BufferedReader(new InputStreamReader(conn.getInputStream()));
            StringBuilder response = new StringBuilder();
            String line;
            while ((line = reader.readLine()) != null) {
                response.append(line);
            }
            reader.close();

            // Parse the JSON array
            org.json.JSONArray jsonArray = new org.json.JSONArray(response.toString());

            if (jsonArray.length() > 0) {
                // Success! Grab the exact pinpoint
                org.json.JSONObject location = jsonArray.getJSONObject(0);
                return new double[]{
                    location.getDouble("lat"),
                    location.getDouble("lon") // OSM uses 'lon' instead of 'lng'
                };
            } else {
                System.out.println("OSM Sniper Failed: Could not find exact street. Falling back to City...");
                // FALLBACK: If the street is too weird, try again with just the City/State
                return getCoordinates(city + " " + state); // Calls your original method
            }

        } catch (Exception e) {
            System.out.println("Geocoding Error: " + e.getMessage());
            return null;
        }
    }
}
