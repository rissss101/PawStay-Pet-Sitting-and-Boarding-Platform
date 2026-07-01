package model;

import java.sql.Timestamp;

public class SitterApplication {

    private int detailsId;
    private int sitterId;
    private String sitterName;
    private String icNumber;
    private String fullAddress;
    private String emergencyContact;
    private String applicationStatus;
    private Timestamp appliedAt;
    private int maxHomeCapacity;
    private int maxWalkingCapacity;
    private String environmentProofImage;
    private String acceptedPets;

    public String getAcceptedPets() {
        return acceptedPets;
    }

    public void setAcceptedPets(String acceptedPets) {
        this.acceptedPets = acceptedPets;
    }
    

    // Getters and Setters
    public int getDetailsId() {
        return detailsId;
    }

    public void setDetailsId(int detailsId) {
        this.detailsId = detailsId;
    }

    public int getSitterId() {
        return sitterId;
    }

    public void setSitterId(int sitterId) {
        this.sitterId = sitterId;
    }

    public String getSitterName() {
        return sitterName;
    }

    public void setSitterName(String sitterName) {
        this.sitterName = sitterName;
    }

    public String getIcNumber() {
        return icNumber;
    }

    public void setIcNumber(String icNumber) {
        this.icNumber = icNumber;
    }

    public String getFullAddress() {
        return fullAddress;
    }

    public void setFullAddress(String fullAddress) {
        this.fullAddress = fullAddress;
    }

    public String getEmergencyContact() {
        return emergencyContact;
    }

    public void setEmergencyContact(String emergencyContact) {
        this.emergencyContact = emergencyContact;
    }

    public String getApplicationStatus() {
        return applicationStatus;
    }

    public void setApplicationStatus(String applicationStatus) {
        this.applicationStatus = applicationStatus;
    }

    public Timestamp getAppliedAt() {
        return appliedAt;
    }

    public void setAppliedAt(Timestamp appliedAt) {
        this.appliedAt = appliedAt;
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

    public String getEnvironmentProofImage() {
        return environmentProofImage;
    }

    public void setEnvironmentProofImage(String environmentProofImage) {
        this.environmentProofImage = environmentProofImage;
    }
}
