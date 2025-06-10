import 'package:flutter/material.dart';

final List<String> _allProjects = ['Project A', 'Project B', 'Project C'];

class DashboardView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Dashboard')),
      body: Row(
        children: [
          Expanded(
            flex: 3,
            child: Center(child: Text('Hier werden alle Aufgaben angezeigt')),
          ),
          Container(
            width: 200,
            color: Theme.of(context).primaryColorLight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Projects', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                Expanded(
                  child: ListView(
                    children: _allProjects.map((proj) {
                      return ListTile(
                        leading: Icon(Icons.folder),
                        title: Text(proj),
                        subtitle: Text('${proj.length} members'),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
