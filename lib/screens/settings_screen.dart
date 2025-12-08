import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.themeMode == ThemeMode.dark;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.settings_outlined, size: 64, color: Colors.grey),
          const SizedBox(height: 24),
          ListTile(
            title: const Text('Dark Mode', style: TextStyle(fontSize: 18)),
            leading: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
            trailing: Switch(
              value: isDark,
              onChanged: (value) {
                themeProvider.toggleTheme(value);
              },
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Daily Notes App v1.0.0',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
