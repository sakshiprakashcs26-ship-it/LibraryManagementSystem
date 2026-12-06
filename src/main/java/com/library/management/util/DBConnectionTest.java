package com.library.management.util;

import java.sql.Connection;
import java.sql.SQLException;

public class DBConnectionTest {

    public static void main(String[] args) {

        try (Connection connection = DBConnection.getConnection()) {

            if (connection != null && !connection.isClosed()) {

                System.out.println("SUCCESS!");
                System.out.println("Java is connected to MySQL!");
                System.out.println("Database: " + connection.getCatalog());

            } else {

                System.out.println("Database connection failed!");
            }

        } catch (SQLException e) {

            System.out.println("Error while testing database connection!");
            e.printStackTrace();
        }
    }
}

