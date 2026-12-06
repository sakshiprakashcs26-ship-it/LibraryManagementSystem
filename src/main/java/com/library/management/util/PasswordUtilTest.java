
package com.library.management.util;

public class PasswordUtilTest {

    public static void main(String[] args) {

        // Sample password for testing only
        String password = "LibraryTest@123";

        // Generate password hash
        String hashedPassword =
                PasswordUtil.hashPassword(password);

        System.out.println("Password hashing completed!");

        // Check that the original password is not stored
        System.out.println(
                "Password stored as plain text: "
                + hashedPassword.equals(password)
        );

        // Verify correct password
        boolean correctPassword =
                PasswordUtil.verifyPassword(
                        password, hashedPassword
                );

        System.out.println(
                "Correct password verification: "
                + correctPassword
        );

        // Verify incorrect password
        boolean wrongPassword =
                PasswordUtil.verifyPassword(
                        "WrongPassword123", hashedPassword
                );

        System.out.println(
                "Wrong password verification: "
                + wrongPassword
        );
    }
}

