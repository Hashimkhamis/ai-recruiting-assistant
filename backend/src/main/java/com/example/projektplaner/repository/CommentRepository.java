package com.example.projektplaner.repository;

import com.example.projektplaner.entities.Comment;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

/**
 * CommentRepository for Phase 3 - Simple queries for frontend integration.
 * 
 * DESIGN PHILOSOPHY: Simple, efficient queries that frontend team can easily use.
 */
@Repository
public interface CommentRepository extends JpaRepository<Comment, Long> {

    /**
     * Get all comments for a specific task, ordered by creation time (oldest first)
     * This is the main query frontend will use to display task comments
     */
    @Query("SELECT c FROM Comment c WHERE c.task.id = :taskId ORDER BY c.createdAt ASC")
    List<Comment> findByTaskIdOrderByCreatedAtAsc(@Param("taskId") Long taskId);

    /**
     * Get all comments for a specific task, ordered by creation time (newest first)
     * Alternative ordering if frontend prefers newest comments first
     */
    @Query("SELECT c FROM Comment c WHERE c.task.id = :taskId ORDER BY c.createdAt DESC")
    List<Comment> findByTaskIdOrderByCreatedAtDesc(@Param("taskId") Long taskId);

    /**
     * Count comments for a specific task
     * Useful for displaying comment counts in task lists
     */
    @Query("SELECT COUNT(c) FROM Comment c WHERE c.task.id = :taskId")
    long countByTaskId(@Param("taskId") Long taskId);

    /**
     * Get all comments by a specific author
     * Useful for user profile views or moderation
     */
    @Query("SELECT c FROM Comment c WHERE c.author.id = :authorId ORDER BY c.createdAt DESC")
    List<Comment> findByAuthorIdOrderByCreatedAtDesc(@Param("authorId") Long authorId);

    /**
     * Check if a user has commented on a specific task
     * Useful for frontend to show participation indicators
     */
    @Query("SELECT COUNT(c) > 0 FROM Comment c WHERE c.task.id = :taskId AND c.author.id = :authorId")
    boolean existsByTaskIdAndAuthorId(@Param("taskId") Long taskId, @Param("authorId") Long authorId);
} 