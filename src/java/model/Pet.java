package model;

public class Pet {

    private int petId;
    private int ownerId;
    private String name;
    private String breed;
    private int age;
    private String careInstructions;
    private String type;
    private String petImage;

    public Pet() {
    }

    public Pet(int ownerId, String name, String breed, int age, String careInstructions, String type, String petImage) {
        this.ownerId = ownerId;
        this.name = name;
        this.breed = breed;
        this.age = age;
        this.careInstructions = careInstructions;
        this.type = type;
        this.petImage = petImage;
    }

    public Pet(int ownerId, String name, String breed, int age, String careInstructions, String type) {
        this.ownerId = ownerId;
        this.name = name;
        this.breed = breed;
        this.age = age;
        this.careInstructions = careInstructions;
        this.type = type;
    }

    // Getters and Setters
    public int getPetId() {
        return petId;
    }

    public void setPetId(int petId) {
        this.petId = petId;
    }

    public int getOwnerId() {
        return ownerId;
    }

    public void setOwnerId(int ownerId) {
        this.ownerId = ownerId;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getBreed() {
        return breed;
    }

    public void setBreed(String breed) {
        this.breed = breed;
    }

    public int getAge() {
        return age;
    }

    public void setAge(int age) {
        this.age = age;
    }

    public String getCareInstructions() {
        return careInstructions;
    }

    public void setCareInstructions(String careInstructions) {
        this.careInstructions = careInstructions;
    }

    public String getType() {
        return type;
    }

    public void setType(String type) {
        this.type = type;
    }

    public String getPetImage() {
        return petImage;
    }

    public void setPetImage(String petImage) {
        this.petImage = petImage;
    }
}
