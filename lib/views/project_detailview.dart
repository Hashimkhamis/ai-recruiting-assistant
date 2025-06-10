import 'package:flutter/material.dart';
import 'project_view.dart';

class ProjectDetailView extends StatelessWidget {
  final Project project;

  const ProjectDetailView({required this.project});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(project.name),
        backgroundColor: Colors.deepPurple,
        leading: BackButton(),
      ),
      body: Row(
        children: [
          // Left section
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(project.name,
                      style:
                      TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  SizedBox(height: 12),
                  Text(
                    'Redesign the company website to improve user experience and update the visual branding.',
                    style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      CircleAvatar(child: Icon(Icons.person)),
                      SizedBox(width: 10),
                      Text('Faris', style: TextStyle(fontWeight: FontWeight.bold)),
                      SizedBox(width: 20),
                      Chip(label: Text('Marketing')),
                      SizedBox(width: 10),
                      Chip(label: Text('Design')),
                    ],
                  ),
                  SizedBox(height: 20),
                  Text('Tasks',
                      style:
                      TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                  SizedBox(height: 10),
                  Expanded(
                    child: ListView(
                      children: [
                        _buildTaskTile('Create initial wireframes', 'Jan. 20',
                            0.3, Colors.blue, 'In Progress'),
                        _buildTaskTile('Develop new homepage', 'Jan. 2024', 0.0,
                            Colors.grey, 'Not Started'),
                        _buildTaskTile('Update contact page design', 'Feb. 5',
                            1.0, Colors.green, 'Completed'),
                        _buildTaskTile('Review final design with team',
                            'Feb. 2024', 0.5, Colors.orange, 'Review'),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),

          // Sidebar
          Container(
            width: 300,
            color: Colors.grey[100],
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Project Info',
                    style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(height: 16),
                _buildInfoRow('Start Date',
                    project.startDate.toLocal().toString().split(' ')[0]),
                _buildInfoRow(
                    'Due Date', project.endDate.toLocal().toString().split(' ')[0]),
                _buildInfoRow('Client', 'Acme Inc.'),
                SizedBox(height: 20),
                Text('Progress', style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 10),
                Center(
                  child: Column(
                    children: [
                      CircularProgressIndicator(
                        value: 0.43,
                        strokeWidth: 6,
                        color: Colors.deepPurple,
                      ),
                      SizedBox(height: 10),
                      Text('43% complete'),
                    ],
                  ),
                ),
                SizedBox(height: 30),
                Text('Activity',
                    style:
                    TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                SizedBox(height: 10),
                _buildActivityItem(
                    'Amanda Faris added contact page update', '2 days ago'),
                _buildActivityItem(
                    'Amanda Faris added new page wireframe', '2 days ago'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskTile(String title, String date, double progress, Color color,
      String status) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: Text('Due: $date'),
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(status, style: TextStyle(color: color)),
          SizedBox(height: 4),
          SizedBox(
            width: 100,
            child: LinearProgressIndicator(
              value: progress,
              color: color,
              backgroundColor: Colors.grey[300],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildInfoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(title), Text(value)],
      ),
    );
  }

  Widget _buildActivityItem(String text, String timeAgo) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          CircleAvatar(radius: 12, child: Icon(Icons.person)),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text, style: TextStyle(fontSize: 13)),
                Text(timeAgo,
                    style: TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          )
        ],
      ),
    );
  }
}
