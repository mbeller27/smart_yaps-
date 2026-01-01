import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';

import '../../main.dart'; // For myAppKey
import '../../data/services/api_service.dart';
import '../themes/app_theme.dart';
import '../../data/models/session_model.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'home_page.dart';
import 'login_page.dart';
import 'support_page.dart';
import 'profile_settings_page.dart';
import '../../core/app_strings.dart';
import '../widgets/settings_item_tile.dart';

class SettingsPage extends StatefulWidget {
  final bool isDarkMode;
  const SettingsPage({super.key, required this.isDarkMode});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  // Local theme state
  late bool _currentIsDarkMode;

  // Preferences
  String _themeMode = 'auto'; // 'light', 'dark', 'auto'
  String _language = 'id';
  bool _notificationsEnabled = true;

  // Profile Data
  String _userName = 'Loading...';
  String _userEmail = '...';
  // String _userPhone = '+62 813 31088548'; // Placeholder matching image design
  String _userBio = 'Tambahkan beberapa kata tentang diri Anda';

  // Stats
  int _totalSessions = 0;
  String _storageUsed = 'Calculating...';

  @override
  void initState() {
    super.initState();
    _currentIsDarkMode = widget.isDarkMode;
    _loadUserProfile();
    _loadPreferences();
    _loadStatistics();
    _calculateStorage();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _themeMode = prefs.getString('theme_mode') ?? 'auto';
      _language = prefs.getString('language') ?? 'id';
      AppStrings.language = _language;
      _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;

      // Load Bio from local prefs as a mockup feature
      _userBio =
          prefs.getString('user_bio') ??
          'Tambahkan beberapa kata tentang diri Anda';
    });
  }

  Future<void> _loadStatistics() async {
    try {
      final stats = await ApiService().getDashboardStats();
      if (mounted) {
        setState(() {
          _totalSessions =
              (stats['mode1_count'] ?? 0) + (stats['mode2_count'] ?? 0);
        });
      }
    } catch (_) {
      // Create defaults
    }
  }

  Future<void> _calculateStorage() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      int totalSize = 0;
      if (await dir.exists()) {
        await for (var entity in dir.list(recursive: true)) {
          if (entity is File) {
            try {
              totalSize += await entity.length();
            } catch (_) {}
          }
        }
      }

      String formattedSize;
      if (totalSize < 1024) {
        formattedSize = '$totalSize B';
      } else if (totalSize < 1024 * 1024) {
        formattedSize = '${(totalSize / 1024).toStringAsFixed(1)} KB';
      } else {
        formattedSize = '${(totalSize / (1024 * 1024)).toStringAsFixed(1)} MB';
      }

      if (mounted) setState(() => _storageUsed = formattedSize);
    } catch (_) {}
  }

  Future<void> _loadUserProfile() async {
    try {
      final profile = await ApiService().getProfile();
      if (mounted) {
        setState(() {
          _userName = profile['username'] ?? 'User';
          _userEmail = profile['email'] ?? 'user@example.com';
        });
      }
    } catch (_) {}
  }

  // --- LOGIC METHODS ---

  Future<void> _saveThemePreference(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme_mode', mode);
    setState(() {
      _themeMode = mode;
      if (mode == 'dark') {
        _currentIsDarkMode = true;
      } else if (mode == 'light') {
        _currentIsDarkMode = false;
      } else {
        _currentIsDarkMode =
            MediaQuery.of(context).platformBrightness == Brightness.dark;
      }
    });
    myAppKey.currentState?.reloadTheme();
  }

  // Show dialog to change theme
  void _showThemeDialog() {
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(AppStrings.get('app_theme')),
        children: [
          SimpleDialogOption(
            child: const Padding(
              padding: EdgeInsets.all(8.0),
              child: Text('Light'),
            ),
            onPressed: () {
              _saveThemePreference('light');
              Navigator.pop(ctx);
            },
          ),
          SimpleDialogOption(
            child: const Padding(
              padding: EdgeInsets.all(8.0),
              child: Text('Dark'),
            ),
            onPressed: () {
              _saveThemePreference('dark');
              Navigator.pop(ctx);
            },
          ),
          SimpleDialogOption(
            child: const Padding(
              padding: EdgeInsets.all(8.0),
              child: Text('Auto'),
            ),
            onPressed: () {
              _saveThemePreference('auto');
              Navigator.pop(ctx);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _saveLanguagePreference(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', lang);
    setState(() {
      _language = lang;
      AppStrings.language = lang;
    });
  }

  Future<void> _toggleNotifications() async {
    final newValue = !_notificationsEnabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', newValue);
    setState(() {
      _notificationsEnabled = newValue;
      if (!newValue) {
        prefs.setBool('notification_sound', false);
      }
    });
  }

  // Reuse logic from previous file
  Future<void> _clearCache() async {
    // ... [Same logic as before, abbreviated for brevity] ...
    // Note: Re-implementing simplified version
    final tempDir = await getTemporaryDirectory();
    if (await tempDir.exists()) {
      try {
        tempDir.deleteSync(recursive: true);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppStrings.get('cache_cleared')),
              backgroundColor: AppTheme.success,
            ),
          );
        }
        _calculateStorage();
      } catch (_) {}
    }
  }

  Future<void> _logout() async {
    await ApiService().logout();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false,
      );
    }
  }

  Future<void> _exportData() async {
    final format = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.get('select_export_format')),
        backgroundColor: _currentIsDarkMode
            ? AppTheme.backgroundDarkAlt
            : Colors.white,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.file_copy, color: AppTheme.primary),
              title: Text(
                AppStrings.get('json_all_data'),
                style: TextStyle(
                  color: _currentIsDarkMode ? Colors.white : Colors.black,
                ),
              ),
              subtitle: Text(
                AppStrings.get('json_desc'),
                style: TextStyle(
                  color: _currentIsDarkMode ? Colors.white70 : Colors.grey,
                ),
              ),
              onTap: () => Navigator.pop(context, 'json'),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf, color: AppTheme.error),
              title: Text(
                AppStrings.get('pdf_per_session'),
                style: TextStyle(
                  color: _currentIsDarkMode ? Colors.white : Colors.black,
                ),
              ),
              subtitle: Text(
                AppStrings.get('pdf_desc'),
                style: TextStyle(
                  color: _currentIsDarkMode ? Colors.white70 : Colors.grey,
                ),
              ),
              onTap: () => Navigator.pop(context, 'pdf'),
            ),
          ],
        ),
      ),
    );

    if (format == 'json') {
      await _exportJSON();
    } else if (format == 'pdf') {
      await _exportPDF();
    }
  }

  Future<void> _exportJSON() async {
    try {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Exporting JSON...'),
          backgroundColor: AppTheme.primary,
          duration: Duration(seconds: 2),
        ),
      );

      List<dynamic> sessions = [];
      try {
        sessions = await ApiService().getHistory();
      } catch (e) {
        debugPrint('Failed to fetch history: $e');
      }

      final exportData = {
        'export_date': DateTime.now().toIso8601String(),
        'app_version': 'v1.0.0',
        'total_sessions': _totalSessions,
        'sessions': sessions,
        'preferences': {'theme_mode': _themeMode, 'language': _language},
      };

      final jsonData = jsonEncode(exportData);
      final dir = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final file = File('${dir.path}/smartyaps_export_$timestamp.json');

      await file.writeAsString(jsonData);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('JSON exported to:\n${file.path}'),
          backgroundColor: AppTheme.success,
          duration: const Duration(seconds: 5),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Export failed: $e'),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  Future<void> _exportPDF() async {
    try {
      final sessions = await ApiService().getHistory();
      if (sessions.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.get('no_sessions_export')),
            backgroundColor: AppTheme.warning,
          ),
        );
        return;
      }

      if (!mounted) return;
      final selectedSession = await showDialog<SessionModel>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(AppStrings.get('select_session')),
          backgroundColor: _currentIsDarkMode
              ? AppTheme.backgroundDarkAlt
              : Colors.white,
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: sessions.length,
              itemBuilder: (context, index) {
                final session = sessions[index];
                final date = session.createdAt;
                final dateStr = '${date.day}/${date.month}/${date.year}';
                return ListTile(
                  leading: Icon(
                    session.mode == 'mode1' ? Icons.mic : Icons.videocam,
                    color: AppTheme.primary,
                  ),
                  title: Text(
                    'Session ${session.mode == 'mode1' ? '1' : '2'}',
                    style: TextStyle(
                      color: _currentIsDarkMode ? Colors.white : Colors.black,
                    ),
                  ),
                  subtitle: Text(
                    dateStr,
                    style: TextStyle(
                      color: _currentIsDarkMode ? Colors.white70 : Colors.grey,
                    ),
                  ),
                  onTap: () => Navigator.pop(context, session),
                );
              },
            ),
          ),
        ),
      );

      if (selectedSession == null || !mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Generating PDF Report...'),
          backgroundColor: AppTheme.primary,
          duration: Duration(seconds: 2),
        ),
      );

      final pdf = pw.Document();
      final date = selectedSession.createdAt;
      final dateStr = '${date.day}/${date.month}/${date.year}';
      final timeStr =
          '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return [
              pw.Header(
                level: 0,
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'SmartYaps Report',
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text('Date: $dateStr'),
                        pw.Text('Time: $timeStr'),
                      ],
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Text(
                'Transcript',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Divider(),
              pw.Text(
                _removeEmojis(selectedSession.transcript ?? 'No Transcript'),
              ),
              pw.SizedBox(height: 20),
              if (selectedSession.feedback != null) ...[
                pw.Text(
                  'AI Feedback',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Divider(),
                pw.Text(_removeEmojis(selectedSession.feedback!)),
              ],
            ];
          },
        ),
      );

      final dir = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final file = File('${dir.path}/smartyaps_report_$timestamp.pdf');
      await file.writeAsBytes(await pdf.save());

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('PDF saved to:\n${file.path}'),
          backgroundColor: AppTheme.success,
        ),
      );
    } catch (e) {
      debugPrint('PDF Error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed: $e'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  String _removeEmojis(String text) {
    return text.replaceAll(RegExp(r'[^\u0000-\u00ff\n\r\t]'), '');
  }

  @override
  Widget build(BuildContext context) {
    // Use AppTheme but overridden for the specific visible style if needed
    final backgroundColor = _currentIsDarkMode
        ? AppTheme.backgroundDark
        : AppTheme.backgroundLight;
    final headerColor = AppTheme.backgroundDarkAlt; // Consistent card color

    return Scaffold(
      backgroundColor: backgroundColor,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(),
          SliverList(
            delegate: SliverChildListDelegate([
              // Account Section
              SectionHeader(title: AppStrings.get('my_account')),
              Container(
                color: _currentIsDarkMode ? headerColor : Colors.white,
                child: Column(
                  children: [
                    ProfileInfoTile(
                      value: _userEmail,
                      label: "Ketuk untuk ganti email",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ProfileSettingsPage(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1, indent: 20, thickness: 0.1),
                    ProfileInfoTile(
                      value: _userName,
                      label: "Username",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ProfileSettingsPage(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1, indent: 20, thickness: 0.1),
                    ProfileInfoTile(
                      value: _userBio,
                      label: "Bio",
                      onTap: () {
                        // TODO: Implement Bio Edit
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Settings Section
              SectionHeader(title: AppStrings.get('settings_title')),
              Container(
                color: _currentIsDarkMode ? headerColor : Colors.white,
                child: Column(
                  children: [
                    SettingsItemTile(
                      icon: Icons.palette_outlined,
                      title: AppStrings.get('app_theme'),
                      iconColor: Colors.purpleAccent,
                      showDivider: true,
                      onTap: _showThemeDialog,
                      trailing: Text(
                        _themeMode.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SettingsItemTile(
                      icon: Icons.notifications_none_outlined,
                      title: AppStrings.get('notifications'),
                      iconColor: Colors.orange,
                      showDivider: true,
                      trailing: Switch(
                        value: _notificationsEnabled,
                        onChanged: (v) => _toggleNotifications(),
                        activeColor: Colors.purpleAccent,
                      ),
                    ),
                    SettingsItemTile(
                      icon: Icons.storage_outlined,
                      title: AppStrings.get('data_storage'),
                      iconColor: Colors.green,
                      showDivider: true,
                      subtitle: _storageUsed,
                      onTap: _clearCache, // Quick action for now
                    ),
                    SettingsItemTile(
                      icon: Icons.language,
                      title: AppStrings.get('language'),
                      iconColor: Colors.pinkAccent,
                      showDivider: true,
                      trailing: Text(
                        _language == 'id' ? 'Indonesia' : 'English',
                        style: const TextStyle(color: Colors.blue),
                      ),
                      onTap: () => _saveLanguagePreference(
                        _language == 'id' ? 'en' : 'id',
                      ),
                    ),
                    SettingsItemTile(
                      icon: Icons.data_usage, // Using as "Other" placeholder
                      title: "Export Data",
                      iconColor: Colors.blue,
                      showDivider: false,
                      onTap: _exportData,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Help Section
              SectionHeader(title: AppStrings.get('help_support')),
              Container(
                color: _currentIsDarkMode ? headerColor : Colors.white,
                child: Column(
                  children: [
                    SettingsItemTile(
                      icon: Icons.chat_bubble_outline,
                      title: "Kirim Pertanyaan",
                      iconColor: Colors.amber,
                      showDivider: true,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SupportPage()),
                      ),
                    ),
                    SettingsItemTile(
                      icon: Icons.privacy_tip_outlined,
                      title: AppStrings.get('privacy_policy'),
                      iconColor: Colors.grey,
                      showDivider: false,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Danger / Footer
              Container(
                color: _currentIsDarkMode ? headerColor : Colors.white,
                child: SettingsItemTile(
                  icon: Icons.logout,
                  title: AppStrings.get('logout'),
                  iconColor: AppTheme.error,
                  onTap: _logout,
                ),
              ),

              const SizedBox(height: 32),
              Center(
                child: Text(
                  "SmartYaps for Android v1.0.0",
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ),
              const SizedBox(height: 32),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 220.0,
      floating: false,
      pinned: true,
      backgroundColor: AppTheme.backgroundDark,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          alignment: Alignment.center,
          children: [
            // Gradient Background
            Container(
              decoration: const BoxDecoration(
                gradient: AppTheme.primaryGradient, // Deep Teal gradient
              ),
            ),
            // Pattern Overlay (Optional, purely aesthetic)

            // User Content
            Positioned(
              bottom: 20,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.2),
                        ),
                        child: CircleAvatar(
                          radius: 40,
                          backgroundColor: AppTheme.deepTeal,
                          child: Text(
                            _userName.isNotEmpty
                                ? _userName[0].toUpperCase()
                                : 'U',
                            style: const TextStyle(
                              fontSize: 32,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: AppTheme.softAmber, // Accent
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _userName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(
                          color: Colors.black26,
                          offset: Offset(0, 2),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                  const Text(
                    "online",
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () {
          if (Navigator.canPop(context)) {
            Navigator.pop(context);
          } else {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const HomePage(title: 'SmartYaps Dashboard'),
              ),
            );
          }
        },
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.search, color: Colors.white),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.qr_code, color: Colors.white),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.more_vert, color: Colors.white),
          onPressed: () {},
        ),
      ],
    );
  }
}
