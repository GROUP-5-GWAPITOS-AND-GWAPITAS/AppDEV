import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_footer.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isRegisterMode = false;
  bool _isLoading = false;
  bool _isWakingServer = false;
  bool _obscurePassword = true;
  String _selectedRole = 'client';
  Timer? _wakeTimer;

  @override
  void dispose() {
    _wakeTimer?.cancel();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: SkillShareColors.lightError,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 5),
        ),
      );
  }

  Future<void> _handleSubmit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final name = _nameController.text.trim();

    if (email.isEmpty || password.isEmpty || (_isRegisterMode && name.isEmpty)) {
      _showError('Please fill in all required fields.');
      return;
    }

    final auth = context.read<AuthProvider>();
    setState(() {
      _isLoading = true;
      _isWakingServer = false;
    });

    _wakeTimer?.cancel();
    _wakeTimer = Timer(const Duration(seconds: 5), () {
      if (mounted && _isLoading) {
        setState(() => _isWakingServer = true);
      }
    });

    String result;
    if (_isRegisterMode) {
      result = await auth.register(name, email, password, _selectedRole);
      if (result == 'success' && mounted) {
        result = await auth.login(email, password);
      }
    } else {
      result = await auth.login(email, password);
    }

    _wakeTimer?.cancel();
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _isWakingServer = false;
    });

    if (result != 'success') {
      final msg = result == 'timeout'
          ? 'Server is waking up. Please wait 30 seconds and try again.'
          : result;
      _showError(msg);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SkillShareColors.lightBackground,
      appBar: const CustomAppBar(
        activePage: SkillShareNavPage.login,
        showUserActions: false,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: Column(
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight > 320
                        ? constraints.maxHeight - 280
                        : 480,
                  ),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: SkillShareSpacing.gutterMd,
                        vertical: SkillShareSpacing.section,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 460),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Branding Header
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'WORK ',
                                  style: SkillShareTextStyles.headlineLg,
                                ),
                                Text(
                                  '| ',
                                  style: TextStyle(
                                    fontFamily: SkillShareTextStyles.displayFont,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                    color: SkillShareColors.brandCoral,
                                  ),
                                ),
                                Text(
                                  'MATCH',
                                  style: SkillShareTextStyles.headlineLg,
                                ),
                              ],
                            ),
                            const SizedBox(height: SkillShareSpacing.gutterXs),
                            Text(
                              _isRegisterMode
                                  ? 'Create your SkillShare account to connect with local pros.'
                                  : 'Sign in to browse jobs, manage offers, and hire verified pros.',
                              textAlign: TextAlign.center,
                              style: SkillShareTextStyles.bodyMd,
                            ),
                            const SizedBox(height: SkillShareSpacing.gutterLg),

                            // White Card
                            Container(
                              padding: const EdgeInsets.all(
                                SkillShareSpacing.gutterXl,
                              ),
                              decoration: BoxDecoration(
                                color: SkillShareColors.lightSurface,
                                borderRadius: BorderRadius.circular(
                                  SkillShareRadius.lg,
                                ),
                                border: Border.all(
                                  color: SkillShareColors.lightOutlineVariant,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.04),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // Mode Tabs (Sign In / Create Account)
                                  Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: SkillShareColors
                                          .lightSurfaceContainerLow,
                                      borderRadius: BorderRadius.circular(
                                        SkillShareRadius.full,
                                      ),
                                      border: Border.all(
                                        color:
                                            SkillShareColors.lightOutlineVariant,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: _AuthModePill(
                                            label: 'Login',
                                            isActive: !_isRegisterMode,
                                            onTap: () => setState(
                                              () => _isRegisterMode = false,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: _AuthModePill(
                                            label: 'Register',
                                            isActive: _isRegisterMode,
                                            onTap: () => setState(
                                              () => _isRegisterMode = true,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(
                                    height: SkillShareSpacing.gutterLg,
                                  ),

                                  if (_isRegisterMode) ...[
                                    const Text(
                                      'Full Name',
                                      style: SkillShareTextStyles.labelLg,
                                    ),
                                    const SizedBox(
                                      height: SkillShareSpacing.gutterXs,
                                    ),
                                    TextField(
                                      controller: _nameController,
                                      decoration: _inputDecoration(
                                        'Marco Villanueva',
                                        Icons.person_outline_rounded,
                                      ),
                                    ),
                                    const SizedBox(
                                      height: SkillShareSpacing.gutterMd,
                                    ),
                                  ],

                                  const Text(
                                    'Email Address',
                                    style: SkillShareTextStyles.labelLg,
                                  ),
                                  const SizedBox(
                                    height: SkillShareSpacing.gutterXs,
                                  ),
                                  TextField(
                                    controller: _emailController,
                                    keyboardType: TextInputType.emailAddress,
                                    decoration: _inputDecoration(
                                      'you@example.com',
                                      Icons.mail_outline_rounded,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: SkillShareSpacing.gutterMd,
                                  ),

                                  const Text(
                                    'Password',
                                    style: SkillShareTextStyles.labelLg,
                                  ),
                                  const SizedBox(
                                    height: SkillShareSpacing.gutterXs,
                                  ),
                                  TextField(
                                    controller: _passwordController,
                                    obscureText: _obscurePassword,
                                    onSubmitted: (_) => _handleSubmit(),
                                    decoration: _inputDecoration(
                                      'Enter your password',
                                      Icons.lock_outline_rounded,
                                    ).copyWith(
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          _obscurePassword
                                              ? Icons.visibility_outlined
                                              : Icons.visibility_off_outlined,
                                          color: SkillShareColors
                                              .lightOnSurfaceVariant,
                                        ),
                                        onPressed: () => setState(
                                          () => _obscurePassword =
                                              !_obscurePassword,
                                        ),
                                      ),
                                    ),
                                  ),

                                  if (_isRegisterMode) ...[
                                    const SizedBox(
                                      height: SkillShareSpacing.gutterMd,
                                    ),
                                    const Text(
                                      'Account Role',
                                      style: SkillShareTextStyles.labelLg,
                                    ),
                                    const SizedBox(
                                      height: SkillShareSpacing.gutterXs,
                                    ),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: RadioListTile<String>(
                                            title: const Text(
                                              'Client',
                                              style: SkillShareTextStyles.bodyMd,
                                            ),
                                            value: 'client',
                                            groupValue: _selectedRole,
                                            activeColor:
                                                SkillShareColors.lightPrimary,
                                            contentPadding: EdgeInsets.zero,
                                            onChanged: (val) => setState(
                                              () => _selectedRole = val!,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: RadioListTile<String>(
                                            title: const Text(
                                              'Pro / Worker',
                                              style: SkillShareTextStyles.bodyMd,
                                            ),
                                            value: 'worker',
                                            groupValue: _selectedRole,
                                            activeColor:
                                                SkillShareColors.lightPrimary,
                                            contentPadding: EdgeInsets.zero,
                                            onChanged: (val) => setState(
                                              () => _selectedRole = val!,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],

                                  const SizedBox(
                                    height: SkillShareSpacing.gutterLg,
                                  ),

                                  // Brand-Coral Primary Login/Register Button
                                  SizedBox(
                                    height: 48,
                                    child: ElevatedButton(
                                      onPressed:
                                          _isLoading ? null : _handleSubmit,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            SkillShareColors.brandCoral,
                                        disabledBackgroundColor:
                                            SkillShareColors.brandCoral
                                                .withOpacity(0.85),
                                        foregroundColor:
                                            SkillShareColors.onBrandCoral,
                                        disabledForegroundColor:
                                            SkillShareColors.onBrandCoral,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            SkillShareRadius.full,
                                          ),
                                        ),
                                      ),
                                      child: _isLoading
                                          ? Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const SizedBox(
                                                  height: 18,
                                                  width: 18,
                                                  child:
                                                      CircularProgressIndicator(
                                                    color: SkillShareColors
                                                        .onBrandCoral,
                                                    strokeWidth: 2,
                                                  ),
                                                ),
                                                if (_isWakingServer) ...[
                                                  const SizedBox(width: 10),
                                                  const Text(
                                                    'Waking up server, please wait...',
                                                    style: TextStyle(
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: SkillShareColors
                                                          .onBrandCoral,
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            )
                                          : Text(
                                              _isRegisterMode
                                                  ? 'Create Account'
                                                  : 'Login',
                                              style: SkillShareTextStyles
                                                  .labelLg
                                                  .copyWith(
                                                color: SkillShareColors
                                                    .onBrandCoral,
                                              ),
                                            ),
                                    ),
                                  ),

                                  const SizedBox(
                                    height: SkillShareSpacing.gutterLg,
                                  ),
                                  const Row(
                                    children: [
                                      Expanded(
                                        child: Divider(
                                          color: SkillShareColors
                                              .lightOutlineVariant,
                                        ),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal:
                                              SkillShareSpacing.gutterMd,
                                        ),
                                        child: Text(
                                          'OR',
                                          style: SkillShareTextStyles.labelSm,
                                        ),
                                      ),
                                      Expanded(
                                        child: Divider(
                                          color: SkillShareColors
                                              .lightOutlineVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(
                                    height: SkillShareSpacing.gutterLg,
                                  ),

                                  // Secondary Google Sign-In Button
                                  SizedBox(
                                    height: 48,
                                    child: OutlinedButton(
                                      onPressed: () async {
                                        await context
                                            .read<AuthProvider>()
                                            .loginWithGoogle();
                                      },
                                      style: OutlinedButton.styleFrom(
                                        backgroundColor:
                                            SkillShareColors.lightSurface,
                                        foregroundColor:
                                            SkillShareColors.lightPrimary,
                                        side: const BorderSide(
                                          color: SkillShareColors
                                              .lightOutlineVariant,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            SkillShareRadius.full,
                                          ),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const Icon(
                                            Icons.g_mobiledata_rounded,
                                            color: SkillShareColors.lightPrimary,
                                            size: 28,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            'Continue with Google',
                                            style: SkillShareTextStyles.labelLg
                                                .copyWith(
                                              color:
                                                  SkillShareColors.lightPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const CustomFooter(activePage: SkillShareNavPage.login),
              ],
            ),
          );
        },
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: SkillShareTextStyles.bodySm,
      prefixIcon: Icon(
        icon,
        color: SkillShareColors.lightOnSurfaceVariant,
        size: 20,
      ),
      filled: true,
      fillColor: SkillShareColors.lightSurfaceContainerLow,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: SkillShareSpacing.gutterMd,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(SkillShareRadius.md),
        borderSide: const BorderSide(
          color: SkillShareColors.lightOutlineVariant,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(SkillShareRadius.md),
        borderSide: const BorderSide(
          color: SkillShareColors.lightOutlineVariant,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(SkillShareRadius.md),
        borderSide: const BorderSide(
          color: SkillShareColors.lightPrimary,
          width: 1.5,
        ),
      ),
    );
  }
}

class _AuthModePill extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _AuthModePill({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(SkillShareRadius.full),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isActive ? SkillShareColors.lightPrimary : Colors.transparent,
          borderRadius: BorderRadius.circular(SkillShareRadius.full),
        ),
        child: Text(
          label,
          style: SkillShareTextStyles.labelMd.copyWith(
            color: isActive
                ? SkillShareColors.lightOnPrimary
                : SkillShareColors.lightOnSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
