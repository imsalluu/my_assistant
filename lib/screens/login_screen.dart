import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme_helper.dart';
import '../controllers/auth_controller.dart';

class LoginScreen extends StatelessWidget {
  final RxBool _isLogin = true.obs;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark 
                ? [const Color(0xFF0F172A), const Color(0xFF1E293B)] 
                : [const Color(0xFFF8FAFC), const Color(0xFFE2E8F0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth > 900) {
              return _buildDesktopLayout(context);
            }
            return _buildMobileLayout(context);
          },
        ),
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    // Premium Centered Glass Card Layout for Desktop/Web
    return Stack(
      children: [
        // Background Elements
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: Theme.of(context).brightness == Brightness.dark
                    ? [const Color(0xFF0F172A), const Color(0xFF334155)]
                    : [const Color(0xFFF8FAFC), const Color(0xFFCBD5E1)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                // Floating Orbs
                Positioned(
                  top: -100,
                  right: -100,
                  child: Container(
                    width: 600,
                    height: 600,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.primary.withValues(alpha: 0.1),
                      boxShadow: [BoxShadow(color: AppTheme.primary.withValues(alpha: 0.2), blurRadius: 100, spreadRadius: 50)],
                    ),
                  ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(begin: const Offset(1, 1), end: const Offset(1.2, 1.2), duration: const Duration(seconds: 5)),
                ),
                Positioned(
                  bottom: -150,
                  left: -150,
                  child: Container(
                    width: 500,
                    height: 500,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.purple.withValues(alpha: 0.05),
                       boxShadow: [BoxShadow(color: Colors.purple.withValues(alpha: 0.1), blurRadius: 100, spreadRadius: 50)],
                    ),
                  ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(begin: const Offset(1, 1), end: const Offset(1.3, 1.3), duration: const Duration(seconds: 7)),
                ),
              ],
            ),
          ),
        ),
        
        // Central Login Card
        Center(
          child: Container(
            width: 480,
            padding: const EdgeInsets.all(48),
            decoration: AppTheme.glassDecoration(context: context, opacity: 0.02).copyWith(
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: Colors.white.withValues(alpha: 0.05), width: 1.0),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 40, spreadRadius: 0, offset: const Offset(0, 20)),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildLoginForm(context),
              ],
            ),
          ),
        ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.1, curve: Curves.easeOutCubic),
        
        // Footer / Version
        Positioned(
          bottom: 24,
          left: 0,
          right: 0,
          child: Center(
            child: Text(
              'SECURE TERMINAL v2.0.4',
              style: TextStyle(
                fontFamily: 'Courier',
                fontSize: 10,
                color: Theme.of(context).brightness == Brightness.dark ? Colors.white30 : Colors.black26,
                letterSpacing: 2,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32.0),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 450),
          child: _buildLoginForm(context),
        ),
      ),
    );
  }

  Widget _buildLoginForm(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Obx(() => Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppTheme.primary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.auto_fix_high_rounded, color: AppTheme.primary, size: 64),
        ).animate().scale(delay: 200.ms, duration: 600.ms, curve: Curves.easeInBack),
        const SizedBox(height: 32),
        Text(
          'MY ASSISTANT',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            letterSpacing: 4,
            color: isDark ? Colors.white : Colors.black,
          ),
        ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2),
        const SizedBox(height: 8),
        Text(
          _isLogin.value ? 'SECURE ACCESS PORTAL' : 'CREATE NEW ACCOUNT',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
            color: AppTheme.primary,
          ),
        ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2),
        const SizedBox(height: 64),
        _buildGlassField(context, _emailController, 'EMAIL ADDRESS', Icons.email_outlined, keyboardType: TextInputType.emailAddress),
        const SizedBox(height: 16),
        _buildGlassField(context, _passwordController, 'ACCESS KEY', Icons.lock_outline, isPassword: true),
        const SizedBox(height: 48),
        _buildSubmitButton(context),
        const SizedBox(height: 24),
        TextButton(
          onPressed: () => _isLogin.value = !_isLogin.value,
          child: Text(
            _isLogin.value ? 'REQUEST NEW CREDENTIALS' : 'ALREADY HAVE AN ACCOUNT?',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              color: isDark ? Colors.white24 : Colors.black26,
              letterSpacing: 1,
            ),
          ),
        ),
      ],
    ));
  }

  Widget _buildGlassField(BuildContext context, TextEditingController ctrl, String hint, IconData icon, {bool isPassword = false, TextInputType? keyboardType}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: AppTheme.glassDecoration(context: context, opacity: 0.05),
      child: TextField(
        controller: ctrl,
        obscureText: isPassword,
        keyboardType: keyboardType,
        style: TextStyle(color: isDark ? Colors.white : Colors.black, fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: AppTheme.primary, size: 20),
          hintText: hint,
          hintStyle: TextStyle(color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.2), letterSpacing: 1, fontSize: 12),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
          filled: true,
          fillColor: Colors.transparent,
          contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        ),
      ),
    ).animate().fadeIn(delay: 600.ms).slideX(begin: 0.1);
  }

  Widget _buildSubmitButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          if (_isLogin.value) {
            AuthController.instance.login(_emailController.text.trim(), _passwordController.text.trim());
          } else {
            AuthController.instance.register(_emailController.text.trim(), _passwordController.text.trim());
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primary,
          foregroundColor: Colors.black,
          padding: const EdgeInsets.symmetric(vertical: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          elevation: 20,
          shadowColor: AppTheme.primary.withValues(alpha: 0.4),
        ),
        child: Text(_isLogin.value ? 'AUTHORIZE' : 'REGISTER', style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2)),
      ),
    ).animate().fadeIn(delay: 800.ms).scale(begin: const Offset(0.9, 0.9));
  }
}
