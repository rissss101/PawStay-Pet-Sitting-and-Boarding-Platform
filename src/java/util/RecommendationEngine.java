package util;

public class RecommendationEngine {

    // The Weight Configuration (Total = 100%)
    private static final double WEIGHT_RATING = 0.40;     // 40%
    private static final double WEIGHT_ACCEPTANCE = 0.25; // 25%
    private static final double WEIGHT_DISTANCE = 0.20;   // 20%
    private static final double WEIGHT_PRICE = 0.15;      // 15%

    // Thresholds for the algorithm
    private static final double MAX_REASONABLE_DISTANCE_KM = 30.0; // Distance where score hits 0
    private static final double MAX_REASONABLE_PRICE = 150.0;      // Price where score hits 0

    /**
     * Calculates the Total Match Score out of 100.
     */
    public static double getDynamicMaxPrice(String rawServiceName) {
        // Clean the JSON array brackets from the database (e.g., '["Boarding"]')
        String service = rawServiceName.replaceAll("[\"\\[\\]]", "").trim();

        switch (service) {
            case "Grooming":
                return 150.0;
            case "Boarding":
                return 100.0;
            case "House Sitting":
                return 80.0;
            case "Pet Daycare":
                return 70.0;
            case "Dog Walking":
                return 50.0;
            default:
                return 100.0; // Fallback safety
        }
    }

    public static double calculateMatchScore(
            double ownerLat, double ownerLon, String ownerPetType,
            double sitterLat, double sitterLon, String acceptedPets,
            double avgRating, int reviewCount,
            double acceptanceRate, double price, String serviceName) {

        // 1. THE HARD GATE (Halal / Pet Compliance)
        // If the owner has a Dog, and Sitter is "Cats Only", score is instantly 0.
        if (ownerPetType != null && ownerPetType.equalsIgnoreCase("Dog") && "Cats Only".equalsIgnoreCase(acceptedPets)) {
            return 0.0;
        }

        // 2. RATINGS SCORE (Max 40 points)
        double ratingScore;
        if (reviewCount == 0) {
            // Give brand new sitters a "neutral" 3.5/5 rating equivalent so they aren't buried at the absolute bottom
            ratingScore = (3.5 / 5.0) * (WEIGHT_RATING * 100);
        } else {
            ratingScore = (avgRating / 5.0) * (WEIGHT_RATING * 100);
            // Optional: Add a tiny +1 point bonus if they have more than 10 reviews (Proven reliability)
            if (reviewCount > 10) {
                ratingScore += 1.0;
            }
        }

        // 3. ACCEPTANCE RATE SCORE (Max 25 points)
        // Rate should be a decimal between 0.0 and 1.0. If new, default to 1.0 (100%)
        double accScore = acceptanceRate * (WEIGHT_ACCEPTANCE * 100);

        // 4. DISTANCE SCORE (Max 20 points)
        double distanceKm = calculateHaversineDistance(ownerLat, ownerLon, sitterLat, sitterLon);
        double distScore = 0.0;
        if (distanceKm <= MAX_REASONABLE_DISTANCE_KM) {
            // The closer they are to 0km, the closer they get to 20 points
            distScore = (1.0 - (distanceKm / MAX_REASONABLE_DISTANCE_KM)) * (WEIGHT_DISTANCE * 100);
        }

        // 5. PRICE SCORE (Max 15 points)
        double maxReasonablePrice = getDynamicMaxPrice(serviceName);
        double pScore = 0.0;

        if (price <= maxReasonablePrice) {
            // Lower price relative to the SPECIFIC service max = higher score
            pScore = (1.0 - (price / maxReasonablePrice)) * (WEIGHT_PRICE * 100);
        }

        // Calculate Total and Cap at 100
        double totalScore = ratingScore + accScore + distScore + pScore;
        return Math.min(100.0, Math.round(totalScore * 10.0) / 10.0);
    }

    /**
     * Calculates the "as the crow flies" distance between two coordinates in
     * kilometers.
     */
    public static double calculateHaversineDistance(double lat1, double lon1, double lat2, double lon2) {
        final int R = 6371; // Radius of the earth in kilometers
        double latDistance = Math.toRadians(lat2 - lat1);
        double lonDistance = Math.toRadians(lon2 - lon1);
        double a = Math.sin(latDistance / 2) * Math.sin(latDistance / 2)
                + Math.cos(Math.toRadians(lat1)) * Math.cos(Math.toRadians(lat2))
                * Math.sin(lonDistance / 2) * Math.sin(lonDistance / 2);
        double c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
        return R * c;
    }

}
