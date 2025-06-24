package com.example.projektplaner.service;

import com.example.projektplaner.dto.CommentDto;
import com.example.projektplaner.entities.Comment;
import com.example.projektplaner.entities.Task;
import com.example.projektplaner.entities.User;
import com.example.projektplaner.exception.CustomExceptions;
import com.example.projektplaner.repository.CommentRepository;
import com.example.projektplaner.repository.TaskRepository;
import com.example.projektplaner.repository.UserRepository;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

/**
 * CommentService for Phase 3 - Simple comment operations for easy frontend integration.
 * 
 * DESIGN PHILOSOPHY: 
 * - Simple methods with clear names
 * - Comprehensive validation and error handling
 * - Easy-to-understand return types
 * - No complex business logic that would confuse frontend team
 */
@Service
@Transactional
public class CommentService {

    private final CommentRepository commentRepository;
    private final TaskRepository taskRepository;
    private final UserRepository userRepository;

    @Autowired
    public CommentService(CommentRepository commentRepository, 
                         TaskRepository taskRepository,
                         UserRepository userRepository) {
        this.commentRepository = commentRepository;
        this.taskRepository = taskRepository;
        this.userRepository = userRepository;
    }

    /**
     * Get all comments for a task (ordered oldest first for conversation flow)
     * This is the main method frontend will use
     */
    public List<CommentDto> getCommentsForTask(Long taskId) {
        // Validate task exists
        if (!taskRepository.existsById(taskId)) {
            throw new CustomExceptions.ResourceNotFoundException("Task with ID " + taskId + " not found");
        }

        List<Comment> comments = commentRepository.findByTaskIdOrderByCreatedAtAsc(taskId);
        return comments.stream()
                .map(this::convertToDto)
                .collect(Collectors.toList());
    }

    /**
     * Add a new comment to a task
     * Simple method for frontend to call when user submits a comment
     */
    public CommentDto addComment(Long taskId, Long authorId, String content) {
        // Validate inputs
        if (content == null || content.trim().isEmpty()) {
            throw new CustomExceptions.ValidationException("Comment content cannot be empty");
        }
        
        if (content.length() > 1000) {
            throw new CustomExceptions.ValidationException("Comment cannot exceed 1000 characters");
        }

        // Get task and author
        Task task = taskRepository.findById(taskId)
                .orElseThrow(() -> new CustomExceptions.ResourceNotFoundException("Task with ID " + taskId + " not found"));
        
        User author = userRepository.findById(authorId)
                .orElseThrow(() -> new CustomExceptions.ResourceNotFoundException("User with ID " + authorId + " not found"));

        // Validate user is member of the project
        boolean isMember = task.getProject().getMembers().stream()
                .anyMatch(member -> member.getUser().getId().equals(authorId));
        
        if (!isMember) {
            throw new CustomExceptions.UnauthorizedAccessException("User is not a member of this project");
        }

        // Create and save comment
        Comment comment = new Comment(content.trim(), task, author);
        Comment savedComment = commentRepository.save(comment);
        
        return convertToDto(savedComment);
    }

    /**
     * Update an existing comment
     * Only the comment author can edit their own comments
     */
    public CommentDto updateComment(Long commentId, Long userId, String newContent) {
        // Validate inputs
        if (newContent == null || newContent.trim().isEmpty()) {
            throw new CustomExceptions.ValidationException("Comment content cannot be empty");
        }
        
        if (newContent.length() > 1000) {
            throw new CustomExceptions.ValidationException("Comment cannot exceed 1000 characters");
        }

        // Get comment
        Comment comment = commentRepository.findById(commentId)
                .orElseThrow(() -> new CustomExceptions.ResourceNotFoundException("Comment with ID " + commentId + " not found"));

        // Validate user can edit this comment (only author can edit)
        if (!comment.getAuthor().getId().equals(userId)) {
            throw new CustomExceptions.UnauthorizedAccessException("Only the comment author can edit this comment");
        }

        // Update comment
        comment.updateContent(newContent.trim());
        Comment savedComment = commentRepository.save(comment);
        
        return convertToDto(savedComment);
    }

    /**
     * Delete a comment
     * Only comment author or project owner can delete comments
     */
    public void deleteComment(Long commentId, Long userId) {
        Comment comment = commentRepository.findById(commentId)
                .orElseThrow(() -> new CustomExceptions.ResourceNotFoundException("Comment with ID " + commentId + " not found"));

        // Check if user can delete this comment
        boolean isAuthor = comment.getAuthor().getId().equals(userId);
        boolean isProjectOwner = comment.getTask().getProject().getMembers().stream()
                .anyMatch(member -> member.getUser().getId().equals(userId) && member.isOwner());

        if (!isAuthor && !isProjectOwner) {
            throw new CustomExceptions.UnauthorizedAccessException("Only comment author or project owner can delete comments");
        }

        commentRepository.delete(comment);
    }

    /**
     * Get comment count for a task
     * Useful for displaying comment counts in task lists
     */
    public long getCommentCount(Long taskId) {
        if (!taskRepository.existsById(taskId)) {
            throw new CustomExceptions.ResourceNotFoundException("Task with ID " + taskId + " not found");
        }
        
        return commentRepository.countByTaskId(taskId);
    }

    /**
     * Check if user has commented on a task
     * Useful for frontend UI indicators
     */
    public boolean hasUserCommented(Long taskId, Long userId) {
        return commentRepository.existsByTaskIdAndAuthorId(taskId, userId);
    }

    /**
     * Convert Comment entity to DTO with all frontend-needed information
     */
    private CommentDto convertToDto(Comment comment) {
        CommentDto dto = new CommentDto();
        dto.setId(comment.getId());
        dto.setContent(comment.getContent());
        dto.setCreatedAt(comment.getCreatedAt());
        dto.setUpdatedAt(comment.getUpdatedAt());
        
        // Task information
        dto.setTaskId(comment.getTask().getId());
        dto.setTaskTitle(comment.getTask().getTitle());
        
        // Author information (denormalized for easy frontend access)
        dto.setAuthorId(comment.getAuthor().getId());
        dto.setAuthorName(comment.getAuthorDisplayName());
        dto.setAuthorEmail(comment.getAuthor().getEmail());
        
        // Status flags
        dto.setEdited(comment.isEdited());
        // Note: canEdit and canDelete will be set by the controller based on current user
        
        return dto;
    }

    /**
     * Convert Comment entity to DTO with permissions for specific user
     * This overloaded method includes permission flags for the current user
     */
    public CommentDto convertToDtoWithPermissions(Comment comment, Long currentUserId) {
        CommentDto dto = convertToDto(comment);
        
        // Set permission flags for current user
        boolean isAuthor = comment.getAuthor().getId().equals(currentUserId);
        boolean isProjectOwner = comment.getTask().getProject().getMembers().stream()
                .anyMatch(member -> member.getUser().getId().equals(currentUserId) && member.isOwner());
        
        dto.setCanEdit(isAuthor);
        dto.setCanDelete(isAuthor || isProjectOwner);
        
        return dto;
    }
} 