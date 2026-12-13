import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../providers/auth_provider.dart';
import 'register_screen.dart';

class SignInDashboard extends StatefulWidget {
  const SignInDashboard({super.key});

  @override
  State<SignInDashboard> createState() => _SignInDashboardState();
}

class _SignInDashboardState extends State<SignInDashboard> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your email and password'),
          backgroundColor: errorColor,
        ),
      );
      return;
    }

    final auth = Provider.of<AuthProvider>(context, listen: false);
    setState(() => _isLoading = true);

    final success = await auth.login(email, password);

    if (mounted) {
      setState(() => _isLoading = false);
      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(auth.lastError ?? 'Invalid email or password'),
            backgroundColor: errorColor,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F3F6),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 450),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: primaryNavy,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.business_center_rounded, color: surfaceWhite, size: 26),
                  ),
                  const SizedBox(height: 16),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("WORK ", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: primaryNavy)),
                      Text("|", style: TextStyle(fontSize: 24, color: accentOrange, fontWeight: FontWeight.bold)),
                      Text(" MATCH", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: primaryNavy)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Sign in to find the best pros.",
                    style: TextStyle(fontSize: 14, color: onSurfaceVariant),
                  ),
                  const SizedBox(height: 32),

                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: surfaceWhite,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: outlineVariant),
                      boxShadow: [
                        BoxShadow(
                          color: primaryNavy.withOpacity(0.09),
                          blurRadius: 32,
                          offset: const Offset(0, 10),
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildLabel("Email"),
                        TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: _inputDecoration("you@example.com", Icons.mail_outline_rounded),
                        ),
                        const SizedBox(height: 16),

                        _buildLabel("Password"),
                        TextField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          onSubmitted: (_) => _handleLogin(),
                          decoration: _inputDecoration("Enter your password", Icons.lock_outline_rounded).copyWith(
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                color: onSurfaceVariant,
                              ),
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _handleLogin,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryNavy,
                              foregroundColor: surfaceWhite,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(color: surfaceWhite, strokeWidth: 2),
                                  )
                                : const Text("Sign In", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                          ),
                        ),

                        const SizedBox(height: 16),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text("Don't have an account? ", style: TextStyle(fontSize: 13, color: onSurfaceVariant)),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const RegisterScreen()),
                                );
                              },
                              child: const Text("Create one", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: accentOrangeText)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        Row(
                          children: [
                            const Expanded(child: Divider(color: outlineVariant)),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Text("OR", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: onSurfaceVariant.withOpacity(0.8))),
                            ),
                            const Expanded(child: Divider(color: outlineVariant)),
                          ],
                        ),
                        const SizedBox(height: 24),

                        SizedBox(
                          height: 48,
                          child: OutlinedButton(
                            onPressed: () async {
                              final auth = Provider.of<AuthProvider>(context, listen: false);
                              await auth.loginWithGoogle();
                            },
                            style: OutlinedButton.styleFrom(
                              backgroundColor: surfaceWhite,
                              foregroundColor: primaryNavy,
                              side: const BorderSide(color: outlineVariant),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.g_mobiledata_rounded, color: Colors.blue, size: 28),
                                SizedBox(width: 8),
                                Text("Continue with Google", style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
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
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: primaryNavy)),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: onSurfaceVariant, size: 20),
      filled: true,
      fillColor: surfaceWhite,
      contentPadding: const EdgeInsets.symmetric(vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primaryNavy, width: 2),
      ),
    );
  }
}
