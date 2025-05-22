package com.example.projektplaner;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * Startet die Anwendung. Bisher ist keine Logik implementiert.
 *
 * @author Justin, Komeil, Hashim
 * @version Mai 2025
 */
@SpringBootApplication
public class DemoApplication {

    /**
     * Der Einstiegspunkt für die Spring Boot-Anwendung.
     * Startet den eingebetteten Webserver und lädt den Anwendungskontext.
     *
     * @param args Die Befehlszeilenargumente, die beim Start übergeben werden.
     */
    public static void main(String[] args) {
        SpringApplication.run(DemoApplication.class, args);
    }

}
