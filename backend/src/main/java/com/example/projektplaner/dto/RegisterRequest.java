package com.example.projektplaner.dto;

import com.fasterxml.jackson.annotation.JsonProperty;
import lombok.Data;

/**
 * ein Daten Tansfer Objekt für die Registrierung.
 *
 * @author Justin
 */
@Data
public class RegisterRequest {
    private String vorname;
    private String nachname;
    private String email;
    private String password;

}