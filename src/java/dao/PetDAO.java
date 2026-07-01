package dao;

import model.Pet;
import util.DBConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class PetDAO {

    public boolean addPet(Pet pet) {
        String sql = "INSERT INTO pet (ownerId, name, breed, age, careInstructions, type, petImage) VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, pet.getOwnerId());
            pstmt.setString(2, pet.getName());
            pstmt.setString(3, pet.getBreed());
            pstmt.setInt(4, pet.getAge());
            pstmt.setString(5, pet.getCareInstructions());
            pstmt.setString(6, pet.getType());
            pstmt.setString(7, pet.getPetImage());
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public List<Pet> getPetsByOwner(int ownerId) {
        List<Pet> pets = new ArrayList<>();
        String sql = "SELECT * FROM pet WHERE ownerId = ?";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, ownerId);
            ResultSet rs = pstmt.executeQuery();
            while (rs.next()) {
                Pet pet = new Pet(
                        rs.getInt("ownerId"),
                        rs.getString("name"),
                        rs.getString("breed"),
                        rs.getInt("age"),
                        rs.getString("careInstructions"),
                        rs.getString("type"),
                        rs.getString("petImage") // Fetching the image path
                );
                pet.setPetId(rs.getInt("petId"));
                pets.add(pet);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return pets;
    }

    public boolean updatePet(Pet pet) {
        String sql = "UPDATE pet SET name=?, type=?, breed=?, age=?, careInstructions=?, petImage=? WHERE petId=? AND ownerId=?";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, pet.getName());
            pstmt.setString(2, pet.getType());
            pstmt.setString(3, pet.getBreed());
            pstmt.setInt(4, pet.getAge());
            pstmt.setString(5, pet.getCareInstructions());
            pstmt.setString(6, pet.getPetImage());
            pstmt.setInt(7, pet.getPetId());
            pstmt.setInt(8, pet.getOwnerId());

            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean deletePet(int petId) {
        String sql = "DELETE FROM pet WHERE petId = ?";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, petId);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public String getPetImagePath(int petId) {
        String path = null;
        String sql = "SELECT petImage FROM pet WHERE petId = ?";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, petId);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                path = rs.getString("petImage");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return path;
    }
}
