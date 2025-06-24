package com.example.projektplaner.exception;

/**
 * Custom exception classes for better error handling and more specific error messages.
 * 
 * @author Backend Team
 * @version Juni 2025
 */
public class CustomExceptions {

    /**
     * Exception thrown when a user tries to register with an email that already exists.
     */
    public static class EmailAlreadyExistsException extends RuntimeException {
        public EmailAlreadyExistsException(String message) {
            super(message);
        }
    }

    /**
     * Exception thrown when a requested resource is not found.
     */
    public static class ResourceNotFoundException extends RuntimeException {
        public ResourceNotFoundException(String message) {
            super(message);
        }
    }

    /**
     * Exception thrown when authentication fails.
     */
    public static class AuthenticationFailedException extends RuntimeException {
        public AuthenticationFailedException(String message) {
            super(message);
        }
    }

    /**
     * Exception thrown when user lacks permission for an operation.
     */
    public static class UnauthorizedAccessException extends RuntimeException {
        public UnauthorizedAccessException(String message) {
            super(message);
        }
    }

    /**
     * Exception thrown when validation fails.
     */
    public static class ValidationException extends RuntimeException {
        public ValidationException(String message) {
            super(message);
        }
    }
} 