package com.example.projektplaner.service;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;

/**
 * Da es noch keine Registrierung gibt, kan mitholfe dieser HashGenerator-Klasse
 * ein künstlich erzeugtes und bcript generiertes Passwort ausgegeben werden.
 * In rawPassword den String einfügen und den Code ausführen -> man bekommt ein bcript Passwort.
 * Mit diesem bcript-Passwort kann man einen User per Hand in die DB einfügen.
 *
 * @author Martin & Justin
 */
public class HashGenerator {
    public static void main(String[] args) {
        String rawPassword = "demo";
        BCryptPasswordEncoder encoder = new BCryptPasswordEncoder();
        String hashedPassword = encoder.encode(rawPassword);
        System.out.println("Klartext: " + rawPassword);
        System.out.println("BCrypt-Hash: " + hashedPassword);
    }
}