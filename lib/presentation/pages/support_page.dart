import 'package:flutter/material.dart';
import '../../core/app_strings.dart';
import '../themes/app_theme.dart';

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.get('support_title'))),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.support_agent_rounded,
              size: 64,
              color: AppTheme.primary,
            ),
            SizedBox(height: 16),
            Text(
              AppStrings.get('need_help'),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(AppStrings.get('contact_us')),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: null, // Placeholder
              child: Text(AppStrings.get('start_chat')),
            ),
          ],
        ),
      ),
    );
  }
}
