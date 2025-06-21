package com.example.projektplaner.dto;

import com.fasterxml.jackson.annotation.JsonProperty;
import lombok.Data;
import jakarta.validation.constraints.NotBlank;

/**
 * ein Daten Tansfer Objekt für die Registrierung.
 *
 * @author Justin
 */
@Data
public class RegisterRequest {
    private String vorname;
    private String nachname;
    @NotBlank(message = "E-Mail darf nicht leer sein")
    private String email;
    @NotBlank(message = "Passwort darf nicht leer sein")
    private String password;

}