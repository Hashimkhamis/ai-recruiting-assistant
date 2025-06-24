import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/comment.dart';
import '../utils/token_helper.dart' as token_helper;

class CommentService {
  static const String baseUrl = 'http://localhost:8080/api/comments';

  // Get all comments for a task
  static Future<List<Comment>> getCommentsForTask(int taskId) async {
    try {
      final token = await token_helper.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/task/$taskId'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      print('[DEBUG] Get comments for task $taskId - Status: ${response.statusCode}');
      print('[DEBUG] Response: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => Comment.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load comments: ${response.statusCode}');
      }
    } catch (e) {
      print('[ERROR] Failed to get comments for task $taskId: $e');
      throw Exception('Failed to load comments: $e');
    }
  }

  // Add a new comment to a task
  static Future<Comment> addComment(int taskId, String content) async {
    try {
      final token = await token_helper.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/task/$taskId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'content': content,
        }),
      );

      print('[DEBUG] Add comment to task $taskId - Status: ${response.statusCode}');
      print('[DEBUG] Response: ${response.body}');

      if (response.statusCode == 201) {
        return Comment.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to add comment: ${response.statusCode}');
      }
    } catch (e) {
      print('[ERROR] Failed to add comment to task $taskId: $e');
      throw Exception('Failed to add comment: $e');
    }
  }

  // Update an existing comment
  static Future<Comment> updateComment(int commentId, String content) async {
    try {
      final token = await token_helper.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final response = await http.put(
        Uri.parse('$baseUrl/$commentId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'content': content,
        }),
      );

      print('[DEBUG] Update comment $commentId - Status: ${response.statusCode}');
      print('[DEBUG] Response: ${response.body}');

      if (response.statusCode == 200) {
        return Comment.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to update comment: ${response.statusCode}');
      }
    } catch (e) {
      print('[ERROR] Failed to update comment $commentId: $e');
      throw Exception('Failed to update comment: $e');
    }
  }

  // Delete a comment
  static Future<void> deleteComment(int commentId) async {
    try {
      final token = await token_helper.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final response = await http.delete(
        Uri.parse('$baseUrl/$commentId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('[DEBUG] Delete comment $commentId - Status: ${response.statusCode}');

      if (response.statusCode != 204) {
        throw Exception('Failed to delete comment: ${response.statusCode}');
      }
    } catch (e) {
      print('[ERROR] Failed to delete comment $commentId: $e');
      throw Exception('Failed to delete comment: $e');
    }
  }

  // Get comment count for a task
  static Future<int> getCommentCount(int taskId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/task/$taskId/count'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      print('[DEBUG] Get comment count for task $taskId - Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> result = json.decode(response.body);
        return result['count'] ?? 0;
      } else {
        return 0; // Return 0 if we can't get the count
      }
    } catch (e) {
      print('[ERROR] Failed to get comment count for task $taskId: $e');
      return 0; // Return 0 on error
    }
  }

  // Check if user has commented on a task
  static Future<bool> hasUserCommented(int taskId) async {
    try {
      final token = await token_helper.getToken();
      if (token == null) {
        return false;
      }

      final response = await http.get(
        Uri.parse('$baseUrl/task/$taskId/user-commented'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('[DEBUG] Check user commented on task $taskId - Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> result = json.decode(response.body);
        return result['hasCommented'] ?? false;
      } else {
        return false;
      }
    } catch (e) {
      print('[ERROR] Failed to check if user commented on task $taskId: $e');
      return false;
    }
  }
} 