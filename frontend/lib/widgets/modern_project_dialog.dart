import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/project.dart';
import '../services/project_service.dart';
import '../core/components/blur_modal.dart';

class ModernProjectDialog extends StatefulWidget {
  final String token;
  final Project? project; // For editing existing projects

  const ModernProjectDialog({super.key, required this.token, this.project});

  @override
  State<ModernProjectDialog> createState() => _ModernProjectDialogState();
}

class _ModernProjectDialogState extends State<ModernProjectDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isLoading = false;
  bool _isDeleting = false;
  String? _errorMessage;

  bool get _isEditing => widget.project != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _titleController.text = widget.project!.title;
      _descriptionController.text = widget.project!.description ?? '';
      _startDate = widget.project!.startDate;
      _endDate = widget.project!.endDate;
    } else {
      _startDate = DateTime.now();
      _endDate = DateTime.now().add(Duration(days: 30));
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveProject() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() {
      _isLoading = true;
      _errorMessage = null; // Clear any previous error
    });

    try {
      // Ensure description is empty string if not provided (backend expects non-null)
      final description = _descriptionController.text.trim();
      final project = Project(
        id: _isEditing ? widget.project!.id : null,
        title: _titleController.text.trim(),
        description: description.isEmpty ? " " : description, // Use space instead of empty string
        startDate: _startDate ?? DateTime.now(),
        endDate: _endDate ?? DateTime.now().add(Duration(days: 30)),
      );

      final projectService = ProjectService(widget.token);
      final savedProject = _isEditing
          ? await projectService.updateProject(project)
          : await projectService.createProject(project);
      
      if (mounted) {
        Navigator.of(context).pop(savedProject);
        // Show success message after modal closes
        Future.delayed(Duration(milliseconds: 100), () {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.white),
                    SizedBox(width: 8),
                    Text(_isEditing ? 'Project updated successfully!' : 'Project created successfully!'),
                  ],
                ),
                backgroundColor: Colors.green.shade400,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            );
          }
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = _getErrorMessage(e.toString());
      });
    }
  }

  String _getErrorMessage(String error) {
    // Handle common backend validation errors with better English messages
    if (error.contains('Beschreibung darf nicht leer sein') || 
        error.contains('description') && error.contains('blank')) {
      return 'Description cannot be empty. Please provide a description or leave it as optional.';
    }
    if (error.contains('Titel darf nicht leer sein') || 
        error.contains('title') && error.contains('blank')) {
      return 'Project title is required. Please enter a project name.';
    }
    if (error.contains('Validation failed')) {
      return 'Please check your input. Some required fields may be missing or invalid.';
    }
    if (error.contains('Already exists') || error.contains('already exists')) {
      return 'A project with this name already exists. Please choose a different name.';
    }
    
    // Default error message
    return 'Failed to ${_isEditing ? 'update' : 'create'} project. Please try again.';
  }



  Future<void> _deleteProject() async {
    if (!_isEditing) return;
    
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Project'),
        content: Text('Are you sure you want to delete "${widget.project!.title}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text('Delete'),
          ),
        ],
      ),
    );
    
    if (confirmed == true) {
      setState(() => _isDeleting = true);
      
      try {
        final projectService = ProjectService(widget.token);
        await projectService.deleteProject(widget.project!.id!);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 8),
                  Text('Project deleted successfully!'),
                ],
              ),
              backgroundColor: Colors.green.shade400,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
          Navigator.of(context).pop('deleted');
        }
      } catch (e) {
        setState(() => _isDeleting = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Icon(Icons.error, color: Colors.white),
                  SizedBox(width: 8),
                  Expanded(child: Text('Failed to delete project: $e')),
                ],
              ),
              backgroundColor: Colors.red.shade400,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
        }
      }
    }
  }

  Future<void> _selectDate({required bool isStartDate}) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate ? (_startDate ?? DateTime.now()) : (_endDate ?? DateTime.now().add(Duration(days: 30))),
      firstDate: DateTime.now().subtract(Duration(days: 365)),
      lastDate: DateTime.now().add(Duration(days: 365 * 2)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.deepPurple.shade600,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.grey.shade800,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
          // Ensure end date is not before start date
          if (_endDate != null && _endDate!.isBefore(picked)) {
            _endDate = picked.add(Duration(days: 30));
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String placeholder,
    required IconData icon,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
        ),
        SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          validator: validator,
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: TextStyle(
              color: Colors.grey.shade400,
              fontSize: 14,
            ),
            prefixIcon: Icon(icon, color: Colors.grey.shade600),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.deepPurple.shade600, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.red.shade400),
            ),
            filled: true,
            fillColor: Colors.grey.shade50,
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildDateField({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
        ),
        SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              children: [
                Icon(icon, color: Colors.grey.shade600),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    date != null ? DateFormat('MMM dd, yyyy').format(date) : 'Select date',
                    style: TextStyle(
                      fontSize: 14,
                      color: date != null ? Colors.grey.shade800 : Colors.grey.shade400,
                    ),
                  ),
                ),
                Icon(Icons.calendar_today, color: Colors.grey.shade400, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Error Message Display
            if (_errorMessage != null) ...[
              Container(
                padding: EdgeInsets.all(16),
                margin: EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: Colors.red.shade600, size: 20),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(
                          color: Colors.red.shade700,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(() => _errorMessage = null),
                      icon: Icon(Icons.close, color: Colors.red.shade600, size: 18),
                      constraints: BoxConstraints(),
                      padding: EdgeInsets.zero,
                    ),
                  ],
                ),
              ),
            ],
            
            // Project Title
            _buildTextField(
              controller: _titleController,
              label: 'Project Title',
              placeholder: 'Enter a descriptive project name',
              icon: Icons.folder_outlined,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Project title is required';
                }
                if (value.trim().length < 3) {
                  return 'Title must be at least 3 characters';
                }
                return null;
              },
            ),
            
            SizedBox(height: 24),
            
            // Project Description
            _buildTextField(
              controller: _descriptionController,
              label: 'Description (Optional)',
              placeholder: 'Describe your project goals and objectives',
              icon: Icons.description_outlined,
              maxLines: 3,
              validator: (value) {
                // Description is optional, but if provided, it should be meaningful
                if (value != null && value.trim().isNotEmpty && value.trim().length < 5) {
                  return 'Description must be at least 5 characters if provided';
                }
                return null;
              },
            ),
            
            SizedBox(height: 24),
            
            // Date Fields
            Row(
              children: [
                Expanded(
                  child: _buildDateField(
                    label: 'Start Date',
                    date: _startDate,
                    onTap: () => _selectDate(isStartDate: true),
                    icon: Icons.play_arrow_rounded,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildDateField(
                    label: 'End Date',
                    date: _endDate,
                    onTap: () => _selectDate(isStartDate: false),
                    icon: Icons.flag_rounded,
                  ),
                ),
              ],
            ),
            
            SizedBox(height: 32),
            
            // Action Buttons
            Row(
              children: [
                // Delete button (only for editing)
                if (_isEditing) ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isDeleting ? null : _deleteProject,
                      icon: _isDeleting
                          ? SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.red.shade600),
                              ),
                            )
                          : Icon(Icons.delete_outline, color: Colors.red.shade600),
                      label: Text(
                        _isDeleting ? 'Deleting...' : 'Delete',
                        style: TextStyle(color: Colors.red.shade600),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        side: BorderSide(color: Colors.red.shade600),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                ],
                
                // Cancel button
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text('Cancel'),
                  ),
                ),
                SizedBox(width: 12),
                
                // Save button
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _saveProject,
                    icon: _isLoading
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Icon(_isEditing ? Icons.save_rounded : Icons.add_rounded),
                    label: Text(_isLoading
                        ? (_isEditing ? 'Updating...' : 'Creating...')
                        : (_isEditing ? 'Update Project' : 'Create Project')),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple.shade600,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Helper function to show the modern project dialog
Future<dynamic> showModernProjectDialog({
  required BuildContext context,
  required String token,
  Project? project,
}) {
  return showBlurModal<dynamic>(
    context: context,
    title: project != null ? 'Edit Project' : 'Create New Project',
    headerIcon: project != null ? Icons.edit_rounded : Icons.folder_outlined,
    child: ModernProjectDialog(token: token, project: project),
    width: 600,
  );
} 