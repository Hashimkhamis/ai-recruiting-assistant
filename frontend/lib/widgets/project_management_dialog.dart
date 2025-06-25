import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/project.dart';
import '../models/user.dart';
import '../core/theme/app_colors.dart';
import '../core/config/api_config.dart';

class ProjectManagementDialog extends StatefulWidget {
  final Project project;
  final String token;
  final VoidCallback onProjectUpdated;

  const ProjectManagementDialog({
    super.key,
    required this.project,
    required this.token,
    required this.onProjectUpdated,
  });

  @override
  State<ProjectManagementDialog> createState() => _ProjectManagementDialogState();
}

class _ProjectManagementDialogState extends State<ProjectManagementDialog> {
  List<Map<String, dynamic>> _members = [];
  Map<String, dynamic>? _myStatus;
  bool _isLoading = true;
  String? _error;
  final _emailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProjectData();
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _loadProjectData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Load members and my status in parallel
      final futures = await Future.wait([
        _loadMembers(),
        _loadMyStatus(),
      ]);

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load project data: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMembers() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/api/members/project/${widget.project.id}'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${widget.token}',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      _members = data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to load members');
    }
  }

  Future<void> _loadMyStatus() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/api/members/project/${widget.project.id}/my-status'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${widget.token}',
      },
    );

    if (response.statusCode == 200) {
      _myStatus = jsonDecode(response.body);
    } else {
      throw Exception('Failed to load membership status');
    }
  }

  Future<void> _addMember() async {
    if (_emailController.text.trim().isEmpty) {
      _showError('Please enter an email address');
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/api/members/project/${widget.project.id}/add'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${widget.token}',
        },
        body: jsonEncode({
          'email': _emailController.text.trim(),
        }),
      );

      if (response.statusCode == 200) {
        _emailController.clear();
        _showSuccess('Member added successfully');
        _loadProjectData();
      } else {
        final error = jsonDecode(response.body);
        _showError(error['error'] ?? 'Failed to add member');
      }
    } catch (e) {
      _showError('Failed to add member: $e');
    }
  }

  Future<void> _transferOwnership(String newOwnerEmail) async {
    final confirmed = await _showConfirmDialog(
      'Transfer Ownership',
      'Are you sure you want to transfer ownership to $newOwnerEmail? You will become a regular member.',
    );

    if (!confirmed) return;

    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/api/members/project/${widget.project.id}/transfer-ownership'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${widget.token}',
        },
        body: jsonEncode({
          'newOwnerEmail': newOwnerEmail,
        }),
      );

      if (response.statusCode == 200) {
        _showSuccess('Ownership transferred successfully');
        _loadProjectData();
        widget.onProjectUpdated();
      } else {
        final error = jsonDecode(response.body);
        _showError(error['error'] ?? 'Failed to transfer ownership');
      }
    } catch (e) {
      _showError('Failed to transfer ownership: $e');
    }
  }

  Future<void> _removeMember(int memberId, String memberName) async {
    final confirmed = await _showConfirmDialog(
      'Remove Member',
      'Are you sure you want to remove $memberName from this project?',
    );

    if (!confirmed) return;

    try {
      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}/api/members/$memberId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${widget.token}',
        },
      );

      if (response.statusCode == 200) {
        _showSuccess('Member removed successfully');
        _loadProjectData();
      } else {
        final error = jsonDecode(response.body);
        _showError(error['error'] ?? 'Failed to remove member');
      }
    } catch (e) {
      _showError('Failed to remove member: $e');
    }
  }

  Future<bool> _showConfirmDialog(String title, String message) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Confirm'),
          ),
        ],
      ),
    ) ?? false;
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Text(message),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _buildMemberTile(Map<String, dynamic> member) {
    final user = member['user'] as Map<String, dynamic>;
    final role = member['role'] as String;
    final isOwner = role == 'OWNER';
    final isMe = _myStatus?['isOwner'] == true && !isOwner; // Can only manage if I'm owner and they're not

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isOwner ? AppColors.primary.withOpacity(0.1) : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isOwner ? AppColors.primary.withOpacity(0.3) : Colors.grey.shade200,
        ),
      ),
      child: Row(
        children: [
          // Avatar
          CircleAvatar(
            backgroundColor: isOwner ? AppColors.primary : Colors.grey.shade400,
            child: Text(
              '${user['vorname']?[0] ?? ''}${user['nachname']?[0] ?? ''}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          
          // User info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '${user['vorname'] ?? ''} ${user['nachname'] ?? ''}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    if (isOwner) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'OWNER',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  user['email'] ?? '',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          
          // Actions
          if (_myStatus?['isOwner'] == true && !isOwner) ...[
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'transfer') {
                  _transferOwnership(user['email']);
                } else if (value == 'remove') {
                  _removeMember(member['id'], '${user['vorname']} ${user['nachname']}');
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'transfer',
                  child: Row(
                    children: [
                      Icon(Icons.swap_horiz, size: 16),
                      SizedBox(width: 8),
                      Text('Transfer Ownership'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'remove',
                  child: Row(
                    children: [
                      Icon(Icons.remove_circle, size: 16, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Remove Member', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
              child: const Icon(Icons.more_vert, color: Colors.grey),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 600,
        height: 700,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.group,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Manage Project',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade800,
                        ),
                      ),
                      Text(
                        widget.project.title,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            if (_error != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error, color: Colors.red.shade600),
                    const SizedBox(width: 8),
                    Expanded(child: Text(_error!)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            
            if (_isLoading) ...[
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(48),
                  child: CircularProgressIndicator(),
                ),
              ),
            ] else ...[
              // Add member section (only for owners)
              if (_myStatus?['isOwner'] == true) ...[
                Text(
                  'Add New Member',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade800,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _emailController,
                        decoration: InputDecoration(
                          hintText: 'Enter email address',
                          prefixIcon: const Icon(Icons.email_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _addMember,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Add'),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
              
              // Members list
              Text(
                'Project Members (${_members.length})',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade800,
                ),
              ),
              const SizedBox(height: 12),
              
              Expanded(
                child: ListView.builder(
                  itemCount: _members.length,
                  itemBuilder: (context, index) {
                    return _buildMemberTile(_members[index]);
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
} 