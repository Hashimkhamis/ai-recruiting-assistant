package com.example.projektplaner.dto;

import lombok.Data;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

import java.time.LocalDateTime;

/**
 * CommentDto for Phase 3 - Simple frontend-friendly comment data transfer.
 * 
 * DESIGN PHILOSOPHY: Keep it simple for frontend team integration.
 * - Clear field names
 * - Proper validation
 * - All necessary display information
 * - No complex nested objects
 */
@Data
public class CommentDto {
    
    private Long id;
    
    @NotBlank(message = "Comment content cannot be empty")
    @Size(max = 1000, message = "Comment cannot exceed 1000 characters")
    private String content;
    
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
    
    // Task information (simple fields for frontend)
    private Long taskId;
    private String taskTitle;
    
    // Author information (denormalized for easy display)
    private Long authorId;
    private String authorName;
    private String authorEmail;
    
    // Status flags for frontend logic
    private boolean isEdited;
    private boolean canEdit; // Can current user edit this comment
    private boolean canDelete; // Can current user delete this comment
    
    /**
     * Helper method to get formatted creation time for frontend display
     */
    public String getFormattedCreatedAt() {
        if (createdAt == null) return "";
        return createdAt.toString(); // Frontend can format as needed
    }
    
    /**
     * Helper method to check if comment is recent (less than 1 hour old)
     */
    public boolean isRecent() {
        if (createdAt == null) return false;
        return createdAt.isAfter(LocalDateTime.now().minusHours(1));
    }
} 