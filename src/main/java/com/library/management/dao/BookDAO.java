

package com.library.management.dao;

import com.library.management.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class BookDAO {

    // Add a new book to the library
    public boolean addBook(
            String title,
            String author,
            String category,
            String isbn,
            int totalCopies,
            String description) throws SQLException {

        if (totalCopies < 1) {
            throw new IllegalArgumentException(
                    "Total copies must be at least 1."
            );
        }

        String sql = """
                INSERT INTO books
                (title, author, category, isbn,
                 total_quantity, available_quantity, description)
                VALUES (?, ?, ?, ?, ?, ?, ?)
                """;

        Connection connection = DBConnection.getConnection();

        if (connection == null) {
            throw new SQLException("Unable to connect to database.");
        }

        try (connection;
             PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setString(1, title);
            statement.setString(2, author);
            statement.setString(3, category);
            statement.setString(4, isbn);
            statement.setInt(5, totalCopies);
            statement.setInt(6, totalCopies);
            statement.setString(7, description);

            return statement.executeUpdate() > 0;
        }
    }

    // Retrieve all books from the database
    public List<Map<String, Object>> getAllBooks()
            throws SQLException {

        List<Map<String, Object>> books = new ArrayList<>();

        String sql = """
                SELECT book_id, title, author, category,
                       isbn, total_quantity, available_quantity
                FROM books
                ORDER BY book_id DESC
                """;

        Connection connection = DBConnection.getConnection();

        if (connection == null) {
            throw new SQLException("Unable to connect to database.");
        }

        try (connection;
             PreparedStatement statement =
                     connection.prepareStatement(sql);
             ResultSet resultSet = statement.executeQuery()) {

            while (resultSet.next()) {

                Map<String, Object> book = new HashMap<>();

                book.put("bookId", resultSet.getLong("book_id"));
                book.put("title", resultSet.getString("title"));
                book.put("author", resultSet.getString("author"));
                book.put("category", resultSet.getString("category"));
                book.put("isbn", resultSet.getString("isbn"));
                book.put("totalQuantity",
                        resultSet.getInt("total_quantity"));
                book.put("availableQuantity",
                        resultSet.getInt("available_quantity"));

                books.add(book);
            }
            
        }

        return books;
    }

    // Retrieve one book using its ID
    public Map<String, Object> getBookById(long bookId)
            throws SQLException {

        String sql = """
                SELECT book_id, title, author, category, isbn,
                       total_quantity, available_quantity, description
                FROM books
                WHERE book_id = ?
                """;

        try (Connection connection = DBConnection.getConnection()) {

            if (connection == null) {
                throw new SQLException("Unable to connect to database.");
            }

            try (PreparedStatement statement =
                         connection.prepareStatement(sql)) {

                statement.setLong(1, bookId);

                try (ResultSet resultSet = statement.executeQuery()) {

                    if (resultSet.next()) {
                        Map<String, Object> book = new HashMap<>();

                        book.put("bookId", resultSet.getLong("book_id"));
                        book.put("title", resultSet.getString("title"));
                        book.put("author", resultSet.getString("author"));
                        book.put("category", resultSet.getString("category"));
                        book.put("isbn", resultSet.getString("isbn"));
                        book.put("totalQuantity",
                                resultSet.getInt("total_quantity"));
                        book.put("availableQuantity",
                                resultSet.getInt("available_quantity"));
                        book.put("description",
                                resultSet.getString("description"));

                        return book;
                    }
                }
            }
        }

        return null;
    }

    // Update an existing book
    public boolean updateBook(
            long bookId,
            String title,
            String author,
            String category,
            String isbn,
            int totalCopies,
            String description) throws SQLException {

        if (totalCopies < 1) {
            throw new IllegalArgumentException(
                    "Total copies must be at least 1."
            );
        }

        String sql = """
                UPDATE books
                SET title = ?,
                    author = ?,
                    category = ?,
                    isbn = ?,
                    available_quantity =
                        available_quantity + (? - total_quantity),
                    total_quantity = ?,
                    description = ?
                WHERE book_id = ?
                  AND ? >= (total_quantity - available_quantity)
                """;

        try (Connection connection = DBConnection.getConnection()) {

            if (connection == null) {
                throw new SQLException("Unable to connect to database.");
            }

            try (PreparedStatement statement =
                         connection.prepareStatement(sql)) {

                statement.setString(1, title);
                statement.setString(2, author);
                statement.setString(3, category);
                statement.setString(4, isbn);
                statement.setInt(5, totalCopies);
                statement.setInt(6, totalCopies);
                statement.setString(7, description);
                statement.setLong(8, bookId);
                statement.setInt(9, totalCopies);

                return statement.executeUpdate() > 0;
            }
        }
    }
    // Delete a book only when it has no borrowing or reservation history
    public boolean deleteBook(long bookId) throws SQLException {

        String sql = """
                DELETE FROM books
                WHERE book_id = ?
                AND NOT EXISTS (
                    SELECT 1
                    FROM borrow_transactions bt
                    WHERE bt.book_id = books.book_id
                )
                AND NOT EXISTS (
                    SELECT 1
                    FROM reservations r
                    WHERE r.book_id = books.book_id
                )
                """;

        try (Connection connection = DBConnection.getConnection()) {

            if (connection == null) {
                throw new SQLException("Unable to connect to database.");
            }

            try (PreparedStatement statement =
                         connection.prepareStatement(sql)) {

                statement.setLong(1, bookId);

                return statement.executeUpdate() > 0;
            }
        }
    }
}
