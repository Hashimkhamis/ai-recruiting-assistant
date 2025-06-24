package com.example.projektplaner.controller;

import com.example.projektplaner.dto.CommentDto;
import com.example.projektplaner.service.CommentService;
import com.example.projektplaner.repository.UserRepository;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;

import jakarta.validation.Valid;
import java.util.List;
import java.util.Map;

/**
 * CommentController for Phase 3 - Simple REST API for task comments.
 * 
 * DESIGN PHILOSOPHY: 
 * - Simple, predictable endpoints
 * - Clear response formats
 * - Easy for frontend team to understand and integrate
 * - Comprehensive error handling
 * - No complex nested endpoints that could confuse frontend developers
 */
@RestController
@RequestMapping("/api/comments")
@CrossOrigin(origins = "*")
public class CommentController {

    private final CommentService commentService;
    private final UserRepository userRepository;

    @Autowired
    public CommentController(CommentService commentService, UserRepository userRepository) {
        this.commentService = commentService;
        this.userRepository = userRepository;
    }

    /**
     * GET /api/comments/task/{taskId}
     * Get all comments for a specific task
     * 
     * Frontend usage example:
     * fetch('/api/comments/task/123')
     */
    @GetMapping("/task/{taskId}")
    public ResponseEntity<List<CommentDto>> getCommentsForTask(@PathVariable Long taskId) {
        List<CommentDto> comments = commentService.getCommentsForTask(taskId);
        return ResponseEntity.ok(comments);
    }

    /**
     * POST /api/comments/task/{taskId}
     * Add a new comment to a task
     * 
     * Frontend usage example:
     * fetch('/api/comments/task/123', {
     *   method: 'POST',
     *   headers: { 'Content-Type': 'application/json', 'Authorization': 'Bearer ' + token },
     *   body: JSON.stringify({ content: 'My comment text' })
     * })
     */
    @PostMapping("/task/{taskId}")
    public ResponseEntity<CommentDto> addComment(
            @PathVariable Long taskId,
            @RequestBody @Valid CommentDto commentDto) {
        
        Long userId = getCurrentUserId();
        CommentDto savedComment = commentService.addComment(taskId, userId, commentDto.getContent());
        return ResponseEntity.status(HttpStatus.CREATED).body(savedComment);
    }

    /**
     * PUT /api/comments/{commentId}
     * Update an existing comment
     * 
     * Frontend usage example:
     * fetch('/api/comments/456', {
     *   method: 'PUT',
     *   headers: { 'Content-Type': 'application/json', 'Authorization': 'Bearer ' + token },
     *   body: JSON.stringify({ content: 'Updated comment text' })
     * })
     */
    @PutMapping("/{commentId}")
    public ResponseEntity<CommentDto> updateComment(
            @PathVariable Long commentId,
            @RequestBody @Valid CommentDto commentDto) {
        
        Long userId = getCurrentUserId();
        CommentDto updatedComment = commentService.updateComment(commentId, userId, commentDto.getContent());
        return ResponseEntity.ok(updatedComment);
    }

    /**
     * DELETE /api/comments/{commentId}
     * Delete a comment
     * 
     * Frontend usage example:
     * fetch('/api/comments/456', {
     *   method: 'DELETE',
     *   headers: { 'Authorization': 'Bearer ' + token }
     * })
     */
    @DeleteMapping("/{commentId}")
    public ResponseEntity<Void> deleteComment(@PathVariable Long commentId) {
        
        Long userId = getCurrentUserId();
        commentService.deleteComment(commentId, userId);
        return ResponseEntity.noContent().build();
    }

    /**
     * GET /api/comments/task/{taskId}/count
     * Get comment count for a task
     * 
     * Frontend usage example:
     * fetch('/api/comments/task/123/count')
     * Returns: { "count": 5 }
     */
    @GetMapping("/task/{taskId}/count")
    public ResponseEntity<Map<String, Long>> getCommentCount(@PathVariable Long taskId) {
        long count = commentService.getCommentCount(taskId);
        return ResponseEntity.ok(Map.of("count", count));
    }

    /**
     * GET /api/comments/task/{taskId}/user-commented
     * Check if current user has commented on a task
     * 
     * Frontend usage example:
     * fetch('/api/comments/task/123/user-commented', {
     *   headers: { 'Authorization': 'Bearer ' + token }
     * })
     * Returns: { "hasCommented": true }
     */
    @GetMapping("/task/{taskId}/user-commented")
    public ResponseEntity<Map<String, Boolean>> hasUserCommented(@PathVariable Long taskId) {
        
        Long userId = getCurrentUserId();
        boolean hasCommented = commentService.hasUserCommented(taskId, userId);
        return ResponseEntity.ok(Map.of("hasCommented", hasCommented));
    }

    /**
     * Helper method to extract user ID from Spring Security context
     */
    private Long getCurrentUserId() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        if (authentication == null || !authentication.isAuthenticated()) {
            throw new RuntimeException("No authenticated user found");
        }
        String username = authentication.getName();
        return userRepository.findByEmail(username)
                .orElseThrow(() -> new RuntimeException("User not found: " + username))
                .getId();
    }
} 