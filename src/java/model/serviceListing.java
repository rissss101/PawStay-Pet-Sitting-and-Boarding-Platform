package model;

public class serviceListing {

    private int listingId;
    private int sitterId;
    private String bio;
    private String services;
    private double pricePerDay;
    private double averageRating;
    private String status;
    private String sitterName;
    private String city;
    private String profileImage;
    private double distance;
    private double latitude;
    private double longitude;
    private String serviceDetails;
    private int maxHomeCapacity;
    private int maxWalkingCapacity;
    private String acceptedPets;
    private double matchScore;
    private int reviewCount;
    private String serviceImage;

    // Default Constructor
    public serviceListing() {
    }

    // Constructor for creating a new listing (without listingId and averageRating)
    public serviceListing(int sitterId, String bio, String services, double pricePerDay, String status) {
        this.sitterId = sitterId;
        this.bio = bio;
        this.services = services;
        this.pricePerDay = pricePerDay;
        this.status = status;
    }

    // Getters and Setters
    public int getListingId() {
        return listingId;
    }

    public void setListingId(int listingId) {
        this.listingId = listingId;
    }

    public int getSitterId() {
        return sitterId;
    }

    public void setSitterId(int sitterId) {
        this.sitterId = sitterId;
    }

    public String getBio() {
        return bio;
    }

    public void setBio(String bio) {
        this.bio = bio;
    }

    public String getServices() {
        return services;
    }

    public void setServices(String services) {
        this.services = services;
    }

    public double getPricePerDay() {
        return pricePerDay;
    }

    public void setPricePerDay(double pricePerDay) {
        this.pricePerDay = pricePerDay;
    }

    public double getAverageRating() {
        return averageRating;
    }

    public void setAverageRating(double averageRating) {
        this.averageRating = averageRating;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public String getSitterName() {
        return sitterName;
    }

    public void setSitterName(String sitterName) {
        this.sitterName = sitterName;
    }

    public String getCity() {
        return city;
    }

    public void setCity(String city) {
        this.city = city;
    }

    public String getProfileImage() {
        return profileImage;
    }

    public void setProfileImage(String profileImage) {
        this.profileImage = profileImage;
    }

    public double getDistance() {
        return distance;
    }

    public void setDistance(double distance) {
        this.distance = distance;
    }

    public double getLatitude() {
        return latitude;
    }

    public void setLatitude(double latitude) {
        this.latitude = latitude;
    }

    public double getLongitude() {
        return longitude;
    }

    public void setLongitude(double longitude) {
        this.longitude = longitude;
    }

    public String getServiceDetails() {
        return serviceDetails;
    }

    public void setServiceDetails(String serviceDetails) {
        this.serviceDetails = serviceDetails;
    }

    public int getMaxHomeCapacity() {
        return maxHomeCapacity;
    }

    public void setMaxHomeCapacity(int maxHomeCapacity) {
        this.maxHomeCapacity = maxHomeCapacity;
    }

    public int getMaxWalkingCapacity() {
        return maxWalkingCapacity;
    }

    public void setMaxWalkingCapacity(int maxWalkingCapacity) {
        this.maxWalkingCapacity = maxWalkingCapacity;
    }

    public String getAcceptedPets() {
        return acceptedPets;
    }

    public void setAcceptedPets(String acceptedPets) {
        this.acceptedPets = acceptedPets;
    }

    public double getMatchScore() {
        return matchScore;
    }

    public void setMatchScore(double matchScore) {
        this.matchScore = matchScore;
    }

    public int getReviewCount() {
        return reviewCount;
    }

    public void setReviewCount(int reviewCount) {
        this.reviewCount = reviewCount;
    }

    public String getServiceImage() {
        return serviceImage;
    }

    public void setServiceImage(String serviceImage) {
        this.serviceImage = serviceImage;
    }
}
