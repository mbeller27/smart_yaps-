import 'package:flutter/material.dart';
import '../../core/app_strings.dart';
import '../themes/app_theme.dart';

class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.get('stats_menu'))),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bar_chart_rounded, size: 64, color: AppTheme.primary),
            const SizedBox(height: 16),
            Text(
              AppStrings.get('advanced_statistics'),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(AppStrings.get('coming_soon_pro')),
          ],
        ),
      ),
    );
  }
}
