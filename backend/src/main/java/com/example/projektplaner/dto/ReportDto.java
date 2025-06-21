package com.example.projektplaner.dto;

import lombok.Data;

import java.util.Date;
import jakarta.validation.constraints.NotBlank;

@Data
public class ReportDto {
    private Long id;
    @NotBlank(message = "Titel darf nicht leer sein")
    private String title;
    @NotBlank(message = "Inhalt darf nicht leer sein")
    private String content;
    private Date createdAt;
} 