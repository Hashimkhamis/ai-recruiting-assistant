package com.example.projektplaner.service;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;

public class HashGenerator {
    public static void main(String[] args) {
        String rawPassword = "demo";
        BCryptPasswordEncoder encoder = new BCryptPasswordEncoder();
        String hashedPassword = encoder.encode(rawPassword);
        System.out.println("Klartext: " + rawPassword);
        System.out.println("BCrypt-Hash: " + hashedPassword);
    }
}