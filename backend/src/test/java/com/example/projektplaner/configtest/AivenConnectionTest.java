package com.example.projektplaner.configtest;

import java.sql.Connection;
import java.sql.DriverManager;

/**
 * Diese Test-Klasse testet, ob die DB bzw. die Cloud erfolgreich
 * verbindet werden kann.
 *
 * @author Justin
 * @version Mai 2025
 */
public class AivenConnectionTest {
    public static void main(String[] args) throws Exception {
        // PostgreSQL-Treiber laden (optional, moderne JVM macht das automatisch)
        Class.forName("org.postgresql.Driver");

        String url = "jdbc:postgresql://pg-3596fa02-projectplaning.j.aivencloud.com:21257/defaultdb?sslmode=require";
        String user = "avnadmin";
        String password = "AVNS_l1llp_y4Dt_iGLb7f3_";

        try (Connection conn = DriverManager.getConnection(url, user, password)) {
            System.out.println("Erfolgreich verbunden!");
        } catch (Exception e) {
            System.err.println("Verbindung fehlgeschlagen: " + e.getMessage());
            e.printStackTrace();
        }
    }
}