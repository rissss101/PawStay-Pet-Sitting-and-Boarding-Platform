package model;

public class SitterPublicProfile {

    private int profileId;
    private int sitterId;
    private String bio;
    private String skills;
    private String galleryImages;
    private double walletBalance;

    // Getters
    public int getProfileId() {
        return profileId;
    }

    public int getSitterId() {
        return sitterId;
    }

    public String getBio() {
        return bio;
    }

    public String getSkills() {
        return skills;
    }

    public String getGalleryImages() {
        return galleryImages;
    }

    // Setters
    public void setProfileId(int profileId) {
        this.profileId = profileId;
    }

    public void setSitterId(int sitterId) {
        this.sitterId = sitterId;
    }

    public void setBio(String bio) {
        this.bio = bio;
    }

    public void setSkills(String skills) {
        this.skills = skills;
    }

    public void setGalleryImages(String galleryImages) {
        this.galleryImages = galleryImages;
    }

    public double getWalletBalance() {
        return walletBalance;
    }

    public void setWalletBalance(double walletBalance) {
        this.walletBalance = walletBalance;
    }
}
