package com.facelogin.db;

public class TestUserDAO {
    public static void main(String[] args) {
        UserDAO dao = new UserDAO();

        // Insert a user
        boolean success = dao.addUser("Abinesh", "Admin", "face123");
        if (success) {
            System.out.println("✅ User inserted successfully!");
        } else {
            System.out.println("❌ User insert failed!");
        }

        // Retrieve a user
        String name = dao.getUserByFaceId("face123");
        if (name != null) {
            System.out.println("👤 User found: " + name);
        } else {
            System.out.println("⚠️ No user found with that Face ID!");
        }
    }
}
