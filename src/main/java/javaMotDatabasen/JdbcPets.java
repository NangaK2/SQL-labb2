package javaMotDatabasen;

import java.sql.*;

public class JdbcPets {

    static void main() throws Exception {

        //För att undvika hårdkodad url & user samt den allra viktigaste -> lösenord
        String url = System.getenv("DB_URL");
        System.out.println(url);

        String user = System.getenv("DB_USER");
        System.out.println(user);

        String password = System.getenv("DB_PASSWORD");
        System.out.println(password);
        System.out.println();
        // ----------------------------------- //

        String sql = "select * from pet";
        System.out.println("-- Ansluter till DB --");
        try (
                Connection conn =
                        DriverManager.getConnection(url, user, password);

                Statement stmt =
                        conn.createStatement();

                ResultSet rs =
                        stmt.executeQuery(sql)
        ) {
            System.out.println("-- Success! Ansluten till DB --");
            System.out.println();

            System.out.println("Husdjurens namn:");
            while(rs.next()) {
                System.out.println(rs.getString("name"));
            }
        }
        catch (SQLException e) {
            System.out.println(e.getMessage());
        }

        System.out.println("Sökresultat:");
        findPetsByName("Misse");
    }

    public static void findPetsByName(String name) throws SQLException {

        String url = System.getenv("DB_URL");
        String user = System.getenv("DB_USER");
        String password = System.getenv("DB_PASSWORD");

        String sql = "SELECT * FROM pet WHERE name = ?";

        try (
                Connection conn =
                        DriverManager.getConnection(url, user, password);

                PreparedStatement stmt =
                        conn.prepareStatement(sql)
        ) {

            stmt.setString(1, name);

            try (ResultSet rs = stmt.executeQuery()) {

                while (rs.next()) {
                    int id = rs.getInt("pet_id");
                    String petName = rs.getString("name");
                    String species = rs.getString("species");
                    int ownerId = rs.getInt("owner_id");

                    System.out.println(id + " " + petName + " " + species + " " + ownerId);
                }
            } catch (SQLException e) {
                System.out.println(e.getMessage());
            }
        }
    }
}