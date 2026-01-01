import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:fl_chart/fl_chart.dart';

import '../themes/app_theme.dart';

import '../../core/app_strings.dart';

class GeminiFeedbackSheet extends StatelessWidget {
  final String title;
  final String feedback;
  final double? score;
  final List<FlSpot>? chartData;
  final Widget? customContent;
  final VoidCallback? onClose;

  const GeminiFeedbackSheet({
    super.key,
    required this.title,
    required this.feedback,
    this.score,
    this.chartData,
    this.customContent,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    // App Theme Colors
    final surfaceColor = AppTheme.surface;
    final primaryGradient = AppTheme.triColorGradient;

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 20,
            offset: Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Drag Handle
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                // Sparkle Icon (Gemini Brand)
                ShaderMask(
                  shaderCallback: (bounds) =>
                      primaryGradient.createShader(bounds),
                  child: const Icon(
                    Icons.auto_awesome,
                    size: 28,
                    color: Colors.white, // Mask requires white base
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                      fontFamily: 'GoogleSans', // Fallback to safe font
                    ),
                  ),
                ),
                if (score != null) ...[
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.info.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppTheme.info.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      "${score!.toInt()}/100",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.info,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Divider(height: 32),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Custom Content (Charts, Metrics, etc.)
                  if (customContent != null) ...[
                    customContent!,
                    const SizedBox(height: 24),
                  ],

                  // Chart Section (Optional legacy support)
                  if (chartData != null && chartData!.isNotEmpty) ...[
                    Container(
                      height: 200,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: LineChart(
                        LineChartData(
                          gridData: FlGridData(show: false),
                          titlesData: FlTitlesData(show: false),
                          borderData: FlBorderData(show: false),
                          lineBarsData: [
                            LineChartBarData(
                              spots: chartData!,
                              isCurved: true,
                              color: AppTheme.info,
                              barWidth: 3,
                              dotData: FlDotData(show: false),
                              belowBarData: BarAreaData(
                                show: true,
                                gradient: LinearGradient(
                                  colors: [
                                    AppTheme.info.withValues(alpha: 0.4),
                                    AppTheme.info.withValues(alpha: 0.0),
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Markdown Feedback
                  MarkdownBody(
                    data: feedback,
                    styleSheet: MarkdownStyleSheet(
                      h1: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                        height: 1.5,
                      ),
                      h2: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                        height: 1.5,
                      ),
                      h3: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade800,
                        height: 1.5,
                      ),
                      p: TextStyle(
                        fontSize: 16,
                        height: 1.6,
                        color: Colors.grey.shade800,
                      ),
                      listBullet: const TextStyle(color: AppTheme.primary),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Footer
          Padding(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: onClose ?? () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey.shade100,
                  foregroundColor: Colors.black87,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(AppStrings.get('close')),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
