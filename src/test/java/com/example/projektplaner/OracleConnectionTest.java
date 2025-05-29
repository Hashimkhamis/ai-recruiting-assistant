package com.example.projektplaner;

import java.sql.Connection;
import java.sql.DriverManager;

/**
 * Diese Test-Klasse testet, ob die DB erfolgreich
 * verbindet werden kann.
 *
 * @author Justin
 * @version Mai 2025
 */
public class OracleConnectionTest {
    public static void main(String[] args) throws Exception {
        Class.forName("oracle.jdbc.OracleDriver");
        Connection conn = DriverManager.getConnection(
                "jdbc:oracle:thin:@oracle.informatik.haw-hamburg.de:1521/inf.informatik.haw-hamburg.de",
                "DB_WTN165", "UFAQ0O5C4YKK6B");
        System.out.println("Erfolgreich verbunden!");
        conn.close();
    }
}
