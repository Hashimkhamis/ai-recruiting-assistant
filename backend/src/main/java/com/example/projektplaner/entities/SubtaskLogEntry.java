package com.example.projektplaner.entities;

import jakarta.persistence.*;
import lombok.Data;
import java.time.LocalDateTime;

/**
 * Log entry for subtask tracking.
 * Stores chronological entries of subtask updates with timestamp, author, and text.
 * 
 * @author Implementation Team
 * @version Juni 2025
 */
@Data
@Entity
@Table(name = "subtask_log_entries")
public class SubtaskLogEntry {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(nullable = false)
    private LocalDateTime timestamp;
    
    @Column(nullable = false)
    private String author;
    
    @Column(columnDefinition = "TEXT")
    private String text;
    
    @ManyToOne
    @JoinColumn(name = "subtask_id", nullable = false)
    private Subtask subtask;
    
    /**
     * Default constructor
     */
    public SubtaskLogEntry() {
        this.timestamp = LocalDateTime.now();
    }
    
    /**
     * Constructor with parameters
     */
    public SubtaskLogEntry(String author, String text, Subtask subtask) {
        this.timestamp = LocalDateTime.now();
        this.author = author;
        this.text = text;
        this.subtask = subtask;
    }
} 