import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _selectedRole = 'client';
  bool _isLoading = false;
  bool _isWakingServer = false;
  Timer? _wakeTimer;

  @override
  void dispose() {
    _wakeTimer?.cancel();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all fields.'),
          backgroundColor: errorColor,
        ),
      );
      return;
    }

    final auth = Provider.of<AuthProvider>(context, listen: false);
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

    final result = await auth.register(name, email, password, _selectedRole);

    if (result == 'success' && mounted) {
      final loginResult = await auth.login(email, password);
      _wakeTimer?.cancel();
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isWakingServer = false;
      });
      if (loginResult == 'success') {
        Navigator.pop(context);
      } else {
        final msg = loginResult == 'timeout'
            ? 'Server is waking up. Please wait 30 seconds and try again.'
            : loginResult;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(msg), backgroundColor: errorColor),
          );
      }
      return;
    }

    _wakeTimer?.cancel();
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _isWakingServer = false;
    });

    final message = result == 'timeout'
        ? 'Server is waking up. Please wait 30 seconds and try again.'
        : result;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: errorColor,
          duration: const Duration(seconds: 5),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F3F6),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: primaryNavy),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  "Create an Account",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: primaryNavy,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Join SkillsShare to get started.",
                  textAlign: TextAlign.center,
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
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildLabel("Full Name"),
                      TextField(
                        controller: _nameController,
                        decoration: _inputDecoration(
                          "John Doe",
                          Icons.person_outline_rounded,
                        ),
                      ),
                      const SizedBox(height: 16),

                      _buildLabel("Email"),
                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: _inputDecoration(
                          "you@example.com",
                          Icons.mail_outline_rounded,
                        ),
                      ),
                      const SizedBox(height: 16),

                      _buildLabel("Password"),
                      TextField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: _inputDecoration(
                          "Create a password",
                          Icons.lock_outline_rounded,
                        ),
                      ),
                      const SizedBox(height: 16),

                      _buildLabel("I am a..."),
                      Row(
                        children: [
                          Expanded(
                            child: RadioListTile<String>(
                              title: const Text(
                                "Client",
                                style: TextStyle(fontSize: 14),
                              ),
                              value: 'client',
                              groupValue: _selectedRole,
                              activeColor: primaryNavy,
                              onChanged: (val) =>
                                  setState(() => _selectedRole = val!),
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<String>(
                              title: const Text(
                                "Worker",
                                style: TextStyle(fontSize: 14),
                              ),
                              value: 'worker',
                              groupValue: _selectedRole,
                              activeColor: primaryNavy,
                              onChanged: (val) =>
                                  setState(() => _selectedRole = val!),
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),
                      SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleRegister,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryNavy,
                            disabledBackgroundColor:
                                primaryNavy.withOpacity(0.85),
                            foregroundColor: surfaceWhite,
                            disabledForegroundColor: surfaceWhite,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isLoading
                              ? Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const SizedBox(
                                      height: 18,
                                      width: 18,
                                      child: CircularProgressIndicator(
                                        color: surfaceWhite,
                                        strokeWidth: 2,
                                      ),
                                    ),
                                    if (_isWakingServer) ...[
                                      const SizedBox(width: 10),
                                      const Text(
                                        "Waking up server, please wait...",
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: surfaceWhite,
                                        ),
                                      ),
                                    ],
                                  ],
                                )
                              : const Text(
                                  "Create Account",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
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
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: primaryNavy,
        ),
      ),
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
