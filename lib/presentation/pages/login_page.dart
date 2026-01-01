import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import '../../data/services/api_service.dart';
import '../../data/services/notification_service.dart';
import 'home_page.dart';
import '../widgets/premium_buttons.dart';
import '../themes/app_theme.dart';
import '../../core/app_strings.dart';
import '../../core/constants.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _apiService = ApiService();

  bool _isLoading = false;
  bool _isRegistering = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  // Animation Controllers
  late AnimationController _auroraController;
  late AnimationController _floatController;
  late Animation<double> _floatAnimation;

  // Parallax offset
  Offset _parallaxOffset = Offset.zero;

  @override
  void initState() {
    super.initState();

    // Aurora animation (slow color shift)
    _auroraController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    // Floating animation for glass orbs
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: -15, end: 15).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );

    // 🚀 Warm-up Backend Connection
    // Fire and forget to wake up Docker container / establish SSL handshake
    _apiService.getDashboardStats().then((_) {}).catchError((_) {});
  }

  @override
  void dispose() {
    _auroraController.dispose();
    _floatController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      if (_isRegistering) {
        final result = await _apiService.register(
          _usernameController.text.trim(),
          _passwordController.text.trim(),
          _nameController.text.trim(),
        );

        if (result['success'] == true) {
          // After successful registration, attempt to log in automatically
          // No need to set _isRegistering to false or show "Account Created! Please Login."
          // The login logic below will handle navigation if successful.
        } else {
          setState(
            () => _errorMessage = result['error'] ?? "Registration Failed.",
          );
          // If registration failed, we don't proceed to login.
          if (mounted) setState(() => _isLoading = false);
          return; // Exit early if registration failed
        }
      }

      // Proceed with login (either after successful registration or if not registering)
      final result = await _apiService.login(
        _usernameController.text.trim(),
        _passwordController.text.trim(),
      );

      if (result['success'] == true) {
        if (!mounted) return;
        // Start notification service
        await NotificationService().paramsUpdate();

        // ⚡ Speed Hack: Navigate immediately, don't wait for fade outs
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const HomePage(title: 'SmartYaps Dashboard'),
            transitionDuration: Duration.zero, // Instant transition
            reverseTransitionDuration: Duration.zero,
          ),
        );
      } else {
        setState(() {
          _errorMessage = result['error'] ?? "Login Failed.";
        });
      }
    } catch (e) {
      setState(() => _errorMessage = "Error: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: GestureDetector(
        // Parallax on touch/drag
        onPanUpdate: (details) {
          setState(() {
            _parallaxOffset = Offset(
              (details.localPosition.dx - size.width / 2) / 30,
              (details.localPosition.dy - size.height / 2) / 30,
            );
          });
        },
        onPanEnd: (_) {
          setState(() => _parallaxOffset = Offset.zero);
        },
        child: Stack(
          children: [
            // Layer 1: Animated Aurora Background
            _buildAuroraBackground(),

            // Layer 2: Floating Glass Orbs (Parallax)
            _buildFloatingOrbs(size),

            // Layer 3: Glass Grain Overlay
            _buildGrainOverlay(),

            // Layer 4: Main Content
            _buildMainContent(size),

            // Layer 5: Server Settings Button
            Positioned(
              top: 50,
              right: 20,
              child: IconButton(
                onPressed: _showServerSettingsDialog,
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.settings_outlined,
                    color: Colors.white70,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showServerSettingsDialog() {
    final hostController = TextEditingController(text: Constants.serverHost);
    bool isPublic = Constants.usePublicUrl;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            backgroundColor: AppTheme.backgroundDark,
            title: const Text(
              "Server Settings",
              style: TextStyle(color: Colors.white),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SwitchListTile(
                  title: const Text(
                    "Use Public URL (Ngrok)",
                    style: TextStyle(color: Colors.white70),
                  ),
                  value: isPublic,
                  onChanged: (val) => setState(() => isPublic = val),
                  activeColor: AppTheme.primary,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: hostController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: "Server Host / Ngrok Domain",
                    labelStyle: TextStyle(color: Colors.white60),
                    hintText: "e.g., xxxx.ngrok-free.app",
                    hintStyle: TextStyle(color: Colors.white30),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white24),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: AppTheme.primary),
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () async {
                  await Constants.updateServerHost(
                    hostController.text.trim(),
                    isPublic,
                  );
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Server URL updated!"),
                        backgroundColor: Colors.green,
                      ),
                    );
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                ),
                child: const Text(
                  "Save",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAuroraBackground() {
    return AnimatedBuilder(
      animation: _auroraController,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(
                math.cos(_auroraController.value * 2 * math.pi),
                math.sin(_auroraController.value * 2 * math.pi),
              ),
              end: Alignment(
                math.cos((_auroraController.value + 0.5) * 2 * math.pi),
                math.sin((_auroraController.value + 0.5) * 2 * math.pi),
              ),
              colors: const [
                AppTheme.backgroundDark, // Solid
                AppTheme.backgroundDarkAlt,
                AppTheme.deepTeal,
                AppTheme.backgroundDark,
              ],
              stops: const [0.0, 0.4, 0.6, 1.0],
            ),
          ),
          child: Stack(
            children: [
              // Aurora glow 1
              Positioned(
                top: -100 + (_auroraController.value * 50),
                right: -50,
                child: Container(
                  width: 400,
                  height: 400,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppTheme.primary.withValues(alpha: 0.3),
                        AppTheme.primary.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
              // Aurora glow 2
              Positioned(
                bottom:
                    -150 +
                    (math.sin(_auroraController.value * 2 * math.pi) * 30),
                left: -100,
                child: Container(
                  width: 500,
                  height: 500,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppTheme.secondary.withValues(alpha: 0.25),
                        AppTheme.secondary.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
              // Aurora glow 3
              Positioned(
                top:
                    200 +
                    (math.cos(_auroraController.value * 2 * math.pi) * 40),
                left: 100,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppTheme.accent.withOpacity(
                          0.2,
                        ), // Keeping minimal for ambiance, or should I go 100% solid?
                        Colors
                            .transparent, // Radial gradients inherently need transparent ends.
                        // If I go 100% solid, I remove the glow entirely.
                        // I'll keep one subtle glow layer but make the objects themselves solid.
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFloatingOrbs(Size size) {
    return AnimatedBuilder(
      animation: _floatAnimation,
      builder: (context, child) {
        return Stack(
          children: [
            // Orb 1 - Top right
            Positioned(
              top: 80 + _floatAnimation.value + _parallaxOffset.dy * 2,
              right: 30 + _parallaxOffset.dx * 3,
              child: _buildGlassOrb(80, AppTheme.primary),
            ),
            // Orb 2 - Middle left
            Positioned(
              top:
                  size.height * 0.4 -
                  _floatAnimation.value +
                  _parallaxOffset.dy * 1.5,
              left: 20 - _parallaxOffset.dx * 2,
              child: _buildGlassOrb(60, AppTheme.secondary),
            ),
            // Orb 3 - Bottom right
            Positioned(
              bottom: 150 + _floatAnimation.value * 0.8 + _parallaxOffset.dy,
              right: 50 + _parallaxOffset.dx * 2.5,
              child: _buildGlassOrb(50, AppTheme.accent),
            ),
            // Orb 4 - Small accent
            Positioned(
              top: size.height * 0.25 + _floatAnimation.value * 0.5,
              right: size.width * 0.3 + _parallaxOffset.dx,
              child: _buildGlassOrb(30, AppTheme.secondaryLight),
            ),
          ],
        );
      },
    );
  }

  Widget _buildGlassOrb(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color, // Solid color
        border: Border.all(color: Colors.white24, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
    );
  }

  Widget _buildGrainOverlay() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.3)],
        ),
      ),
    );
  }

  Widget _buildMainContent(Size size) {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo with glow
              _buildLogo(),
              const SizedBox(height: 40),

              // Main Glass Card with Parallax
              Transform.translate(
                offset: Offset(
                  _parallaxOffset.dx * 0.5,
                  _parallaxOffset.dy * 0.5,
                ),
                child: _buildLoginCard(),
              ),

              const SizedBox(height: 30),

              // Footer
              Text(
                "SmartYaps © 2025",
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.3),
                  fontSize: 12,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Column(
      children: [
        // Animated Logo
        AnimatedBuilder(
          animation: _floatAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, _floatAnimation.value * 0.3),
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppTheme.primaryGradient,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withValues(alpha: 0.5),
                      blurRadius: 40,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.mic_rounded,
                  color: Colors.white,
                  size: 50,
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 24),

        // App Name with gradient
        ShaderMask(
          shaderCallback: (bounds) =>
              AppTheme.triColorGradient.createShader(bounds),
          child: const Text(
            "SmartYaps",
            style: TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          AppStrings.get('app_tagline'),
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.6),
            fontSize: 14,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildLoginCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.15),
                Colors.white.withValues(alpha: 0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.2),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 30,
                offset: const Offset(0, 15),
              ),
            ],
          ),
          child: Column(
            children: [
              // Title
              Text(
                _isRegistering
                    ? AppStrings.get('create_account')
                    : AppStrings.get('welcome_back'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _isRegistering
                    ? AppStrings.get('create_account_subtitle')
                    : AppStrings.get('sign_in_subtitle'),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 32),

              // Name field (register only)
              if (_isRegistering) ...[
                _buildGlassTextField(
                  controller: _nameController,
                  hint: AppStrings.get('full_name'),
                  icon: Icons.person_outline_rounded,
                ),
                const SizedBox(height: 16),
              ],

              // Email field
              _buildGlassTextField(
                controller: _usernameController,
                hint: AppStrings.get('email_hint'),
                icon: Icons.email_outlined,
              ),
              const SizedBox(height: 16),

              // Password field
              _buildGlassTextField(
                controller: _passwordController,
                hint: AppStrings.get('password_hint'),
                icon: Icons.lock_outline_rounded,
                isPassword: true,
              ),
              const SizedBox(height: 28),

              // Submit Button
              _buildSubmitButton(),

              // Error message
              if (_errorMessage != null) ...[
                const SizedBox(height: 20),
                _buildErrorMessage(),
              ],

              const SizedBox(height: 24),

              // Toggle Register/Login
              _buildToggleButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGlassTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword ? _obscurePassword : false,
        style: const TextStyle(color: Colors.white, fontSize: 16),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            color: Colors.white.withValues(alpha: 0.4),
            fontSize: 15,
          ),
          prefixIcon: Icon(
            icon,
            color: Colors.white.withValues(alpha: 0.5),
            size: 22,
          ),
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: Colors.white.withValues(alpha: 0.5),
                    size: 22,
                  ),
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 18,
          ),
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return PremiumButton(
      text: _isRegistering
          ? AppStrings.get('create_account_btn')
          : AppStrings.get('sign_in_btn'),
      onPressed: _submit,
      isLoading: _isLoading,
      width: double.infinity,
      gradient: [AppTheme.primary, AppTheme.secondary],
    );
  }

  Widget _buildErrorMessage() {
    final isSuccess = _errorMessage!.contains("Created");
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: (isSuccess ? Colors.green : Colors.red).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: (isSuccess ? Colors.greenAccent : Colors.redAccent).withValues(
            alpha: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isSuccess ? Icons.check_circle_outline : Icons.error_outline,
            color: isSuccess ? Colors.greenAccent : Colors.redAccent,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _errorMessage!,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleButton() {
    return TextButton(
      onPressed: () {
        setState(() {
          _isRegistering = !_isRegistering;
          _errorMessage = null;
          _passwordController.clear();
        });
      },
      child: RichText(
        text: TextSpan(
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.6),
            fontSize: 14,
          ),
          children: [
            TextSpan(
              text: _isRegistering
                  ? AppStrings.get('already_have_account')
                  : AppStrings.get('new_here'),
            ),
            TextSpan(
              text: _isRegistering
                  ? AppStrings.get('sign_in_btn')
                  : AppStrings.get(
                      'create_account',
                    ), // Reusing keys slightly differently if needed, or create specific keys
              style: const TextStyle(
                color: AppTheme.secondary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
