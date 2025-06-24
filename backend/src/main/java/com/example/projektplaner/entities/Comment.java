package com.example.projektplaner.entities;

import jakarta.persistence.*;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

import java.time.LocalDateTime;

/**
 * Comment Entity for Phase 3 - Simple Task Comments System
 * 
 * PHASE 3 FEATURES:
 * - Simple comments on tasks
 * - User attribution and timestamps
 * - Easy frontend integration with minimal complexity
 * - No activity feed (as requested - keeping it simple)
 * 
 * @author Justin, Hashim
 * @version Juni 2025
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
@Entity
@Table(name = "comments")
public class Comment {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    /**
     * The comment text content
     */
    @Column(nullable = false, length = 1000)
    private String content;

    /**
     * When the comment was created
     */
    @Column(nullable = false)
    private LocalDateTime createdAt;

    /**
     * When the comment was last updated (if edited)
     */
    private LocalDateTime updatedAt;

    /**
     * The task this comment belongs to
     */
    @ManyToOne(optional = false)
    @JoinColumn(name = "task_id", nullable = false)
    private Task task;

    /**
     * The user who wrote this comment
     */
    @ManyToOne(optional = false)
    @JoinColumn(name = "author_id", nullable = false)
    private User author;

    /**
     * Constructor for creating new comments
     */
    public Comment(String content, Task task, User author) {
        this.content = content;
        this.task = task;
        this.author = author;
        this.createdAt = LocalDateTime.now();
    }

    /**
     * Update the comment content and set updated timestamp
     */
    public void updateContent(String newContent) {
        this.content = newContent;
        this.updatedAt = LocalDateTime.now();
    }

    /**
     * Check if comment has been edited
     */
    public boolean isEdited() {
        return updatedAt != null;
    }

    /**
     * Get display name of the author
     */
    public String getAuthorDisplayName() {
        return author.getVorname() + " " + author.getNachname();
    }
} 