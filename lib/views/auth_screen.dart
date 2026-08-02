import 'dart:io' show Platform;

import 'package:bitsdojo_window/bitsdojo_window.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../providers/auth_provider.dart';
import 'dot_fields.dart';

final _buttonColors = WindowButtonColors(
  iconNormal: const Color(0xFFA0A0A0),
  mouseOver: const Color(0xFF2B2B36),
  mouseDown: const Color(0xFF3B3B48),
  iconMouseOver: Colors.white,
  iconMouseDown: Colors.white,
);

final _closeButtonColors = WindowButtonColors(
  mouseOver: const Color(0xFFE81123),
  mouseDown: const Color(0xFFF1707A),
  iconNormal: const Color(0xFFA0A0A0),
  iconMouseOver: Colors.white,
  iconMouseDown: Colors.white,
);

class CustomTitleBar extends StatelessWidget {
  final String title;

  const CustomTitleBar({super.key, this.title = 'RankGPT'});

  @override
  Widget build(BuildContext context) {
    final isDesktop = !kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS);

    if (!isDesktop) {
      return Container(
        color: const Color(0xFF111115),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: SafeArea(
          bottom: false,
          child: Row(
            children: [
              SvgPicture.asset(
                'assets/icons/logo.svg',
                height: 20,
                colorFilter: const ColorFilter.mode(
                  AppTheme.primaryAccent,
                  BlendMode.srcIn,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return WindowTitleBarBox(
      child: Container(
        color: const Color(0xFF111115),
        child: Row(
          children: [
            Expanded(
              child: MoveWindow(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: [
                      SvgPicture.asset(
                        'assets/icons/logo.svg',
                        height: 24,
                        colorFilter: const ColorFilter.mode(
                          AppTheme.primaryAccent,
                          BlendMode.srcIn,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        title,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Row(
              children: [
                MinimizeWindowButton(colors: _buttonColors),
                MaximizeWindowButton(colors: _buttonColors),
                CloseWindowButton(colors: _closeButtonColors),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLogin = true;

  void _submit() async {
    final auth = context.read<AuthProvider>();
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    if (_isLogin) {
      await auth.login(username, password);
    } else {
      await auth.register(username, password);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: Column(
        children: [
          const CustomTitleBar(title: 'RankGPT - Authentication'),
          Expanded(
            child: Stack(
              children: [
                const Positioned.fill(
                  child: DotField(
                    dotRadius: 2.0,
                    dotSpacing: 22.0,
                    bulgeStrength: 25.0,
                    glowRadius: 0.0,
                    gradientFrom: AppTheme.primaryAccent,
                    gradientTo: Color(0xFFA855F7),
                    glowColor: AppTheme.primaryAccent,
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24.0),
                      child: SizedBox(
                        width: 420,
                        child: AppTheme.buildBlurCard(
                          child: Padding(
                            padding: const EdgeInsets.all(32.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SvgPicture.asset(
                                  'assets/icons/logo.svg',
                                  height: 160,
                                  colorFilter: const ColorFilter.mode(
                                    AppTheme.textPrimary,
                                    BlendMode.srcIn,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  _isLogin ? "Sign in to your account" : "Create a new account",
                                  style: const TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 28),
                                TextField(
                                  controller: _usernameController,
                                  style: const TextStyle(
                                    color: AppTheme.textPrimary,
                                    fontSize: 14,
                                  ),
                                  decoration: const InputDecoration(
                                    hintText: "Username",
                                    prefixIcon: Icon(
                                      Icons.person_outline,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                TextField(
                                  controller: _passwordController,
                                  obscureText: true,
                                  style: const TextStyle(
                                    color: AppTheme.textPrimary,
                                    fontSize: 14,
                                  ),
                                  decoration: const InputDecoration(
                                    hintText: "Password",
                                    prefixIcon: Icon(
                                      Icons.lock_outline,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                ),
                                if (auth.errorMessage != null) ...[
                                  const SizedBox(height: 16),
                                  Text(
                                    auth.errorMessage!,
                                    style: const TextStyle(
                                      color: Colors.redAccent,
                                      fontSize: 12.5,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                                const SizedBox(height: 24),
                                SizedBox(
                                  width: double.infinity,
                                  height: 48,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppTheme.primaryAccent,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: auth.isLoading ? null : _submit,
                                    child: auth.isLoading
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : Text(
                                            _isLogin ? "Sign In" : "Register",
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                TextButton(
                                  onPressed: () {
                                    setState(() {
                                      _isLogin = !_isLogin;
                                    });
                                  },
                                  child: Text(
                                    _isLogin
                                        ? "Don't have an account? Register"
                                        : "Already have an account? Sign In",
                                    style: const TextStyle(
                                      color: AppTheme.textSecondary,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
