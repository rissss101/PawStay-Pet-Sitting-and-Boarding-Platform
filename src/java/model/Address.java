package model;

public class Address {

    private int addressId;
    private int userId;
    private String unitNo; // <-- NEW
    private String street;
    private String city;
    private String state;
    private String zipCode;
    private double latitude;
    private double longitude;

    public Address() {
    }

    public Address(int userId, String unitNo, String street, String city, String state, String zipCode) {
        this.userId = userId;
        this.unitNo = unitNo;
        this.street = street;
        this.city = city;
        this.state = state;
        this.zipCode = zipCode;
    }

    // Getters and Setters
    public int getAddressId() {
        return addressId;
    }

    public void setAddressId(int addressId) {
        this.addressId = addressId;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public String getUnitNo() {
        return unitNo;
    } // <-- NEW

    public void setUnitNo(String unitNo) {
        this.unitNo = unitNo;
    } // <-- NEW

    public String getStreet() {
        return street;
    }

    public void setStreet(String street) {
        this.street = street;
    }

    public String getCity() {
        return city;
    }

    public void setCity(String city) {
        this.city = city;
    }

    public String getState() {
        return state;
    }

    public void setState(String state) {
        this.state = state;
    }

    public String getZipCode() {
        return zipCode;
    }

    public void setZipCode(String zipCode) {
        this.zipCode = zipCode;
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
}
