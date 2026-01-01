import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/services/api_service.dart';
import '../themes/app_theme.dart';
import '../widgets/premium_buttons.dart';
import 'login_page.dart';
import '../../core/app_strings.dart';

class ProfileSettingsPage extends StatefulWidget {
  const ProfileSettingsPage({super.key});

  @override
  State<ProfileSettingsPage> createState() => _ProfileSettingsPageState();
}

class _ProfileSettingsPageState extends State<ProfileSettingsPage> {
  final _formKeyProfile = GlobalKey<FormState>();
  final _formKeyPassword = GlobalKey<FormState>();

  // Controllers
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _oldPassController = TextEditingController();
  final _newPassController = TextEditingController();
  final _confirmPassController = TextEditingController();

  String _name = 'Loading...';
  String _email = '...';

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _oldPassController.dispose();
    _newPassController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

  Future<void> _loadUserProfile() async {
    try {
      final profile = await ApiService().getProfile();
      if (mounted) {
        setState(() {
          _name = profile['username'] ?? 'User';
          _email = profile['email'] ?? 'user@email.com';

          // Populate controllers for editing
          _nameController.text = _name;
          _emailController.text = _email;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _name =
              'User SmartYaps'; // This could also be localized if it's a default placeholder
          _email = 'user@smartyaps.com';
        });
      }
    }
  }

  Future<void> _updateProfile() async {
    if (!_formKeyProfile.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final result = await ApiService().updateProfile(
      name: _nameController.text.isNotEmpty ? _nameController.text : null,
      email: _emailController.text.isNotEmpty ? _emailController.text : null,
    );

    setState(() => _isLoading = false);

    if (mounted) {
      if (result['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.get('profile_updated')),
            backgroundColor: AppTheme.success,
          ),
        );
        _nameController.clear();
        _emailController.clear();

        // Refresh data
        await _loadUserProfile();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['error'] ?? AppStrings.get('profile_update_failed'),
            ),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  Future<void> _updatePassword() async {
    if (!_formKeyPassword.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final result = await ApiService().changePassword(
      oldPassword: _oldPassController.text,
      newPassword: _newPassController.text,
      confirmPassword: _confirmPassController.text,
    );

    setState(() => _isLoading = false);

    if (mounted) {
      if (result['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.get('password_updated')),
            backgroundColor: AppTheme.success,
          ),
        );
        _oldPassController.clear();
        _newPassController.clear();
        _confirmPassController.clear();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['error'] ?? AppStrings.get('password_update_failed'),
            ),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  Future<void> _deleteAccount() async {
    // First confirmation
    final firstConfirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('⚠️ ${AppStrings.get('delete_account_confirm')}'),
        content: Text(AppStrings.get('delete_account_msg')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppStrings.get('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: Text(AppStrings.get('continue')),
          ),
        ],
      ),
    );

    if (firstConfirm != true || !mounted) return;

    // Second confirmation (safety)
    final secondConfirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('🚨 ${AppStrings.get('final_confirm')}'),
        content: Text(AppStrings.get('final_delete_msg')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppStrings.get('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: Text(AppStrings.get('delete_account_btn')),
          ),
        ],
      ),
    );

    if (secondConfirm == true && mounted) {
      // Show loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final result = await ApiService().deleteAccount();

      if (mounted) {
        Navigator.pop(context); // Close loading

        if (result['success']) {
          // Clear local data
          final prefs = await SharedPreferences.getInstance();
          await prefs.clear();

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppStrings.get('account_deleted')),
                backgroundColor: AppTheme.success,
              ),
            );

            // Navigate to login
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const LoginPage()),
              (route) => false,
            );
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                result['error'] ?? AppStrings.get('account_delete_failed'),
              ),
              backgroundColor: AppTheme.error,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppTheme.backgroundDark : AppTheme.backgroundLight;
    final contentColor = isDark ? AppTheme.backgroundDarkAlt : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    final hintColor = isDark ? Colors.white54 : Colors.grey;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(
          AppStrings.get('my_profile'),
          style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: textColor),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Avatar Section
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.primary,
                boxShadow: AppTheme.primaryShadow,
              ),
              child: const Center(
                child: Icon(Icons.person, size: 50, color: Colors.white),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _name,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            Text(_email, style: TextStyle(fontSize: 14, color: hintColor)),

            const SizedBox(height: 32),

            // Edit Profile Form
            _buildSectionHeader(AppStrings.get('edit_profile'), isDark),
            _buildSettingsCard(
              contentColor,
              Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKeyProfile,
                  child: Column(
                    children: [
                      _buildTextField(
                        AppStrings.get('full_name'),
                        _nameController,
                        false,
                        textColor,
                        hintColor,
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        AppStrings.get('email'),
                        _emailController,
                        false,
                        textColor,
                        hintColor,
                      ),
                      const SizedBox(height: 16),
                      PremiumButton(
                        text: AppStrings.get('save_profile'),
                        onPressed: _isLoading ? null : _updateProfile,
                        isLoading: _isLoading,
                        height: 44,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Change Password Form
            _buildSectionHeader(AppStrings.get('change_password'), isDark),
            _buildSettingsCard(
              contentColor,
              Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKeyPassword,
                  child: Column(
                    children: [
                      _buildTextField(
                        AppStrings.get('old_password'),
                        _oldPassController,
                        true,
                        textColor,
                        hintColor,
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        AppStrings.get('new_password'),
                        _newPassController,
                        true,
                        textColor,
                        hintColor,
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        AppStrings.get('confirm_password'),
                        _confirmPassController,
                        true,
                        textColor,
                        hintColor,
                      ),
                      const SizedBox(height: 16),
                      PremiumButton(
                        text: AppStrings.get('update_password'),
                        onPressed: _isLoading ? null : _updatePassword,
                        isOutlined: true,
                        isLoading: _isLoading,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Danger Zone
            _buildSettingsCard(
              contentColor,
              ListTile(
                title: Text(
                  AppStrings.get('delete_account_permanent'),
                  style: const TextStyle(
                    color: AppTheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                leading: const Icon(
                  Icons.delete_forever,
                  color: AppTheme.error,
                ),
                onTap: _deleteAccount,
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: isDark ? Colors.white60 : Colors.grey.shade600,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingsCard(Color contentColor, Widget child) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: contentColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.softShadow,
        border: Border.all(color: Colors.white12),
      ),
      child: ClipRRect(borderRadius: BorderRadius.circular(16), child: child),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    bool isPassword,
    Color textColor,
    Color hintColor,
  ) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword,
      style: TextStyle(color: textColor),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: hintColor),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.white12),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide(color: AppTheme.primary, width: 1.5),
        ),
        filled: true,
        fillColor: textColor == Colors.white
            ? AppTheme.backgroundDarkAlt
            : Colors.grey.shade50,
      ),
      validator: (value) {
        if (isPassword) {
          if (value == null || value.isEmpty) {
            return AppStrings.get('required_field');
          }
          if (label == AppStrings.get('new_password') && value.length < 8) {
            return AppStrings.get('min_8_chars');
          }
        }
        return null;
      },
    );
  }
}
