package model;

import java.sql.Timestamp;

public class SitterUpdateRequest {

    private int requestId;
    private int sitterId;
    private String sitterName;
    private String requestedChanges; // The JSON string
    private String supportingProofs; // The comma-separated image string
    private String status;
    private Timestamp requestedAt;

    // Getters and Setters
    public int getRequestId() {
        return requestId;
    }

    public void setRequestId(int requestId) {
        this.requestId = requestId;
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

    public String getRequestedChanges() {
        return requestedChanges;
    }

    public void setRequestedChanges(String requestedChanges) {
        this.requestedChanges = requestedChanges;
    }

    public String getSupportingProofs() {
        return supportingProofs;
    }

    public void setSupportingProofs(String supportingProofs) {
        this.supportingProofs = supportingProofs;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public Timestamp getRequestedAt() {
        return requestedAt;
    }

    public void setRequestedAt(Timestamp requestedAt) {
        this.requestedAt = requestedAt;
    }
}
