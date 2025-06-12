import 'package:flutter/material.dart';
import '../core/components/ui_constants.dart';

class SettingsView extends StatelessWidget {
  final String token;

  const SettingsView({super.key, required this.token});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UIConstants.backgroundDefault,
      appBar: AppBar(
        title: const Text('Settings', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: UIConstants.backgroundDefault,
        elevation: 0.5,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('General', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CircleAvatar(radius: 36, backgroundImage: AssetImage('assets/avatar.png')),
                  const SizedBox(width: 16),
                  ElevatedButton(onPressed: () {}, child: const Text('Upload / Change')),
                ],
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 20,
                runSpacing: 16,
                children: [
                  SizedBox(
                    width: 300,
                    child: TextFormField(
                      initialValue: 'Ananda Faris',
                      decoration: const InputDecoration(labelText: 'Full Name'),
                    ),
                  ),
                  SizedBox(
                    width: 300,
                    child: TextFormField(
                      initialValue: 'ananda@email.com',
                      decoration: const InputDecoration(labelText: 'Email Address'),
                    ),
                  ),
                  SizedBox(
                    width: 300,
                    child: DropdownButtonFormField(
                      value: 'Light',
                      decoration: const InputDecoration(labelText: 'Thema'),
                      items: const [
                        DropdownMenuItem(value: 'Light', child: Text('Light')),
                        DropdownMenuItem(value: 'Dark', child: Text('Dark')),
                      ],
                      onChanged: (_) {},
                    ),
                  ),
                  SizedBox(
                    width: 300,
                    child: DropdownButtonFormField(
                      value: 'English',
                      decoration: const InputDecoration(labelText: 'Language'),
                      items: const [
                        DropdownMenuItem(value: 'English', child: Text('English')),
                        DropdownMenuItem(value: 'Deutsch', child: Text('Deutsch')),
                      ],
                      onChanged: (_) {},
                    ),
                  ),
                  SizedBox(
                    width: 300,
                    child: TextFormField(
                      initialValue: 'DD.MM.YYYY',
                      decoration: const InputDecoration(labelText: 'Date Format'),
                    ),
                  ),
                  SizedBox(
                    width: 300,
                    child: DropdownButtonFormField(
                      value: '(GMT+01:00) Central European Time',
                      decoration: const InputDecoration(labelText: 'Time Zone'),
                      items: const [
                        DropdownMenuItem(
                          value: '(GMT+01:00) Central European Time',
                          child: Text('(GMT+01:00) Central European Time'),
                        ),
                      ],
                      onChanged: (_) {},
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              const Text('Security & Activity', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Expanded(
                    child: TextField(
                      obscureText: true,
                      decoration: InputDecoration(labelText: 'Password'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(onPressed: () {}, child: const Text('Change')),
                ],
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('2-Factor Auth'),
                value: false,
                onChanged: (val) {},
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text('Last login: 2024-05-12, 15:30'),
                  const Spacer(),
                  ElevatedButton(onPressed: () {}, child: const Text('View details')),
                ],
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              const Text('Notifications', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              SwitchListTile(title: const Text('Projects'), value: true, onChanged: (val) {}),
              SwitchListTile(title: const Text('Messages'), value: true, onChanged: (val) {}),
              SwitchListTile(title: const Text('Calendar'), value: true, onChanged: (val) {}),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              const Text('Account', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ListTile(
                title: const Text('Manage devices'),
                onTap: () {},
              ),
              ListTile(
                title: const Text('Delete account'),
                onTap: () {},
              )
            ],
          ),
        ),
      ),
    );
  }
}