import 'package:flutter/material.dart';
import 'ui_constants.dart';

class RightSidebar extends StatelessWidget {
  const RightSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      height: double.infinity, // ensures full height
      color: UIConstants.backgroundSidebar,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile
            Row(
              children: [
                const CircleAvatar(radius: 20, backgroundImage: AssetImage('assets/avatar.png')),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('Ananda Faris', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('Premium Account', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Projects
            const Text('Projects', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...['Flazz', 'Hour', 'Circles', 'Rewatch', 'Layers'].map(
                  (project) => ListTile(
                dense: true,
                leading: const CircleAvatar(radius: 10, backgroundImage: AssetImage('assets/avatar.png')),
                title: Text(project, style: const TextStyle(fontSize: 14)),
                trailing: Text(
                  '${(4 + project.length) % 10 + 5} members',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Friends
            const Text('Friends', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...[
              'Jenny Wilson',
              'Robert Fox',
              'Cody Fisher',
              'Wade Warren',
              'Dianne Russell'
            ].map(
                  (name) => ListTile(
                dense: true,
                leading: const CircleAvatar(radius: 12, backgroundImage: AssetImage('assets/avatar.png')),
                title: Text(name, style: const TextStyle(fontSize: 14)),
                subtitle: const Text('UX Researcher', style: TextStyle(fontSize: 12)),
              ),
            ),
            const SizedBox(height: 24),

            // Activities
            const Text('Activities', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...[
              'Just finished a task App Wireframe',
              'Just finished a task Secondary Conduct Research'
            ].map(
                  (activity) => ListTile(
                dense: true,
                leading: const CircleAvatar(radius: 12, backgroundImage: AssetImage('assets/avatar.png')),
                title: Text(activity, style: const TextStyle(fontSize: 13)),
                subtitle: const Text('3 minutes ago', style: TextStyle(fontSize: 11, color: Colors.grey)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}