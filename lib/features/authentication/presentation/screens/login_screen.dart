import 'package:flutter/material.dart';

import '../../../../app/app_shell.dart';
import '../../../../core/auth/auth_controller.dart';
import '../../../../core/auth/user_role.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/localization/app_language.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../../core/widgets/medi_trace_logo.dart';

import 'forgot_password_screen.dart';
import '../widgets/auth_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  UserRole _selectedRole = UserRole.doctor;
  bool _rememberMe = true;

  final AuthController _authController = AuthController.instance;
  final ThemeController _themeController = ThemeController.instance;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // --------------------------------------------------
  // AUTHENTICATION
  // --------------------------------------------------

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await _authController.signIn(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (!success) {
      _showError(_authController.errorMessage ?? 'Login failed.');
      return;
    }

    final user = _authController.currentUser;

    if (user == null || user.role != _selectedRole) {
      _authController.signOut();
      _showError('The selected account type does not match your account.');
      return;
    }

    Navigator.of(context)
        .pushReplacement(MaterialPageRoute(builder: (_) => const AppShell()));
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message.tr),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _openForgotPassword() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()));
  }

  // --------------------------------------------------
  // APPEARANCE TOGGLE
  // --------------------------------------------------

  Widget _buildAppearanceSelector(ThemeData theme) {
    return AnimatedBuilder(
      animation: _themeController,
      builder: (context, child) {
        final currentTheme = Theme.of(context);
        final isDark = currentTheme.brightness == Brightness.dark;

        return Tooltip(
          message: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                _themeController.setThemeMode(
                  isDark ? ThemeMode.light : ThemeMode.dark,
                );
              },
              borderRadius: BorderRadius.circular(30),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: currentTheme.colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: currentTheme.dividerColor.withValues(alpha: 0.8),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      transitionBuilder: (child, animation) {
                        return RotationTransition(
                          turns: animation,
                          child: FadeTransition(
                            opacity: animation,
                            child: child,
                          ),
                        );
                      },
                      child: Icon(
                        isDark
                            ? Icons.light_mode_rounded
                            : Icons.dark_mode_rounded,
                        key: ValueKey(isDark),
                        size: 19,
                        color: AppColors.teal,
                      ),
                    ),
                    const SizedBox(width: 9),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Text(
                        isDark ? 'Light Mode'.tr : 'Dark Mode'.tr,
                        key: ValueKey(isDark),
                        style: currentTheme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // --------------------------------------------------
  // LANGUAGE TOGGLE
  // --------------------------------------------------

  Widget _buildLanguageSelector(ThemeData theme) {
    return AnimatedBuilder(
      animation: LanguageController.instance,
      builder: (context, child) {
        final currentTheme = Theme.of(context);
        final isArabic = LanguageController.instance.isArabic;

        return Tooltip(
          message: isArabic ? 'English' : 'العربية',
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => LanguageController.instance.toggle(),
              borderRadius: BorderRadius.circular(30),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: currentTheme.colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: currentTheme.dividerColor.withValues(alpha: 0.8),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.language, size: 18, color: AppColors.teal),
                    const SizedBox(width: 8),
                    Text(
                      isArabic ? 'English' : 'العربية',
                      style: currentTheme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // --------------------------------------------------
  // ROLE SELECTOR
  // --------------------------------------------------

  Widget _buildRoleOption({
    required UserRole role,
    required String label,
    required IconData icon,
    required bool isSelected,
    required ThemeData theme,
  }) {
    return Expanded(
      child: InkWell(
        onTap: _authController.isLoading
            ? null
            : () {
                if (_selectedRole == role) return;

                setState(() {
                  _selectedRole = role;
                });
              },
        borderRadius: BorderRadius.circular(9),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            gradient: isSelected
                ? const LinearGradient(
                    colors: [AppColors.teal, Color(0xFF168F82)],
                  )
                : null,
            color: isSelected ? null : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.teal.withValues(alpha: 0.20),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected
                    ? Colors.white
                    : theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isSelected
                        ? Colors.white
                        : theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoleSelector(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sign in as'.tr,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: theme.brightness == Brightness.dark
                ? AppColors.darkCanvas
                : const Color(0xFFE9F0EF),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: theme.dividerColor.withValues(alpha: 0.9),
            ),
          ),
          child: Row(
            children: [
              _buildRoleOption(
                role: UserRole.doctor,
                label: 'Doctor',
                icon: Icons.medical_services_outlined,
                isSelected: _selectedRole == UserRole.doctor,
                theme: theme,
              ),
              const SizedBox(width: 4),
              _buildRoleOption(
                role: UserRole.nurse,
                label: 'Nurse',
                icon: Icons.healing_outlined,
                isSelected: _selectedRole == UserRole.nurse,
                theme: theme,
              ),
              const SizedBox(width: 4),
              _buildRoleOption(
                role: UserRole.pharmacist,
                label: 'Pharmacist',
                icon: Icons.medication_outlined,
                isSelected: _selectedRole == UserRole.pharmacist,
                theme: theme,
              ),
              const SizedBox(width: 4),
              _buildRoleOption(
                role: UserRole.admin,
                label: 'Admin',
                icon: Icons.admin_panel_settings_outlined,
                isSelected: _selectedRole == UserRole.admin,
                theme: theme,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // BRAND PANEL
  // --------------------------------------------------

  Widget _buildBrandPanel(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;

    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.textSecondary;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const MediTraceLogo(
          iconWidth: 165,
          showText: true,
          fontSize: 28,
          spacing: 15,
        ),

        const SizedBox(height: 23),

        Container(
          width: 66,
          height: 4,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.teal, Color(0xFF69C6B5)],
            ),
            borderRadius: BorderRadius.circular(10),
          ),
        ),

        const SizedBox(height: 23),

        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Text(
            'A smarter approach to patient identification and medication verification.'
                .tr,
            style: theme.textTheme.bodyLarge?.copyWith(
              height: 1.8,
              color: secondaryText,
            ),
          ),
        ),

        const SizedBox(height: 34),

        _buildFeatureItem(
          icon: Icons.verified_user_outlined,
          text: 'Reliable patient verification',
          theme: theme,
        ),

        const SizedBox(height: 17),

        _buildFeatureItem(
          icon: Icons.medication_outlined,
          text: 'Medication safety management',
          theme: theme,
        ),

        const SizedBox(height: 17),

        _buildFeatureItem(
          icon: Icons.devices_outlined,
          text: 'Connected clinical devices',
          theme: theme,
        ),

        const SizedBox(height: 38),

        Row(
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: const BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 9),
            Flexible(
              child: Text(
                'A safer approach to clinical verification'.tr,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: secondaryText,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFeatureItem({
    required IconData icon,
    required String text,
    required ThemeData theme,
  }) {
    final isDark = theme.brightness == Brightness.dark;

    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.teal.withValues(alpha: isDark ? 0.17 : 0.12),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.teal.withValues(alpha: 0.17)),
          ),
          child: Icon(icon, color: AppColors.teal, size: 18),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            text.tr,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // LOGIN HEADER
  // --------------------------------------------------

  Widget _buildLoginHeading(ThemeData theme) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const MediTraceLogo(
          iconWidth: 105,
          showText: true,
          fontSize: 19,
          spacing: 10,
        ),

        const SizedBox(height: 17),

        Text(
          'Welcome Back'.tr,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: theme.colorScheme.onSurface,
            letterSpacing: LanguageController.instance.isArabic ? 0 : -0.5,
          ),
        ),

        const SizedBox(height: 7),

        Text(
          'Sign in to your MediTrace account.'.tr,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // LOGIN CARD
  // --------------------------------------------------

  Widget _buildLoginCard(ThemeData theme) {
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 27),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : const Color(0xFFFCFDFD),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : const Color(0xFFD7E4E1),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.22)
                : const Color(0xFF244D48).withValues(alpha: 0.10),
            blurRadius: 38,
            spreadRadius: 1,
            offset: const Offset(0, 17),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _buildLanguageSelector(theme),
                const SizedBox(width: 10),
                _buildAppearanceSelector(theme),
              ],
            ),

            const SizedBox(height: 18),

            _buildLoginHeading(theme),

            const SizedBox(height: 30),

            _buildRoleSelector(theme),

            const SizedBox(height: 24),

            AuthTextField(
              controller: _emailController,
              label: 'Email Address',
              hint: 'Enter your email',
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your email.'.tr;
                }

                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                    .hasMatch(value.trim())) {
                  return 'Please enter a valid email address.'.tr;
                }

                return null;
              },
            ),

            const SizedBox(height: 19),

            AuthTextField(
              controller: _passwordController,
              label: 'Password',
              hint: 'Enter your password',
              prefixIcon: Icons.lock_outline,
              obscureText: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) {
                if (!_authController.isLoading) {
                  _signIn();
                }
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your password.'.tr;
                }

                return null;
              },
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: Checkbox(
                    value: _rememberMe,
                    onChanged: _authController.isLoading
                        ? null
                        : (value) {
                            setState(() {
                              _rememberMe = value ?? false;
                            });
                          },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Remember me'.tr,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                TextButton(
                  onPressed: _authController.isLoading
                      ? null
                      : _openForgotPassword,
                  child: Text('Forgot password?'.tr),
                ),
              ],
            ),

            const SizedBox(height: 22),

            SizedBox(
              height: 50,
              child: FilledButton(
                onPressed: _authController.isLoading ? null : _signIn,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.navy,
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shadowColor: AppColors.navy.withValues(alpha: 0.2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _authController.isLoading
                    ? const SizedBox(
                        width: 21,
                        height: 21,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        'Sign In'.tr,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 23),

            Divider(color: theme.dividerColor.withValues(alpha: 0.8)),

            const SizedBox(height: 13),

            Text(
              'MediTrace Healthcare Management System'.tr,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // BUILD
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: _authController,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          body: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _LoginWavePainter(
                    isDark: theme.brightness == Brightness.dark,
                  ),
                ),
              ),

              SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 950;

                    return Center(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: isWide ? 42 : 20,
                          vertical: 30,
                        ),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1160),
                          child: isWide
                              ? Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      flex: 5,
                                      child: Padding(
                                        padding: const EdgeInsets.only(
                                          right: 55,
                                        ),
                                        child: _buildBrandPanel(theme),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 5,
                                      child: _buildLoginCard(theme),
                                    ),
                                  ],
                                )
                              : ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 480,
                                  ),
                                  child: _buildLoginCard(theme),
                                ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// --------------------------------------------------
// LOGIN BACKGROUND WAVES
// --------------------------------------------------

class _LoginWavePainter extends CustomPainter {
  final bool isDark;

  const _LoginWavePainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final baseColor = isDark ? AppColors.darkCanvas : const Color(0xFFF0F5F3);

    final waveOne = isDark ? const Color(0xFF193C3B) : const Color(0xFFD6EAE4);

    final waveTwo = isDark ? const Color(0xFF1B4848) : const Color(0xFFC6E2D9);

    final waveThree = isDark
        ? const Color(0xFF18343D)
        : const Color(0xFFE0ECE8);

    final paint = Paint()..style = PaintingStyle.fill;

    canvas.drawColor(baseColor, BlendMode.src);

    // Top wave.
    final topPath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.13)
      ..cubicTo(
        size.width * 0.77,
        size.height * 0.20,
        size.width * 0.37,
        size.height * 0.02,
        0,
        size.height * 0.23,
      )
      ..close();

    paint.color = waveThree.withValues(alpha: isDark ? 0.55 : 0.88);

    canvas.drawPath(topPath, paint);

    // Bottom main wave.
    final bottomPath = Path()
      ..moveTo(0, size.height * 0.82)
      ..cubicTo(
        size.width * 0.22,
        size.height * 0.72,
        size.width * 0.52,
        size.height * 0.94,
        size.width,
        size.height * 0.77,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    paint.color = waveOne.withValues(alpha: isDark ? 0.72 : 0.92);

    canvas.drawPath(bottomPath, paint);

    // Secondary bottom wave.
    final secondaryPath = Path()
      ..moveTo(0, size.height * 0.91)
      ..cubicTo(
        size.width * 0.30,
        size.height * 0.80,
        size.width * 0.66,
        size.height * 1.03,
        size.width,
        size.height * 0.87,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    paint.color = waveTwo.withValues(alpha: isDark ? 0.45 : 0.82);

    canvas.drawPath(secondaryPath, paint);

    // Decorative soft circles.
    final circlePaint = Paint()
      ..color = AppColors.teal.withValues(alpha: isDark ? 0.07 : 0.09);

    canvas.drawCircle(
      Offset(size.width * 0.05, size.height * 0.38),
      size.width * 0.13,
      circlePaint,
    );

    canvas.drawCircle(
      Offset(size.width * 0.95, size.height * 0.18),
      size.width * 0.10,
      circlePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _LoginWavePainter oldDelegate) {
    return oldDelegate.isDark != isDark;
  }
}
