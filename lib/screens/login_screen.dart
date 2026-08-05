import 'package:flutter/material.dart';
import 'package:laporpadang1/core/theme/app_colors.dart';
import 'package:laporpadang1/core/widgets/minang_pattern.dart';
import 'package:laporpadang1/core/widgets/app_logo.dart';
import 'package:laporpadang1/providers/auth_provider.dart';
import 'package:laporpadang1/screens/register_screen.dart';
import 'package:laporpadang1/screens/home_screen.dart';
import 'package:laporpadang1/screens/admin_dashboard_screen.dart';
import 'package:laporpadang1/services/notification_polling_service.dart';
import 'package:provider/provider.dart';
import 'package:laporpadang1/core/utils/extensions.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(decoration: const BoxDecoration(gradient: AppColors.primaryGradient)),
          const MinangPattern(opacity: 0.08, color: AppColors.white),
          SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 40),
                    Center(
                      child: Column(children: [
                        const AppLogo(size: 80, borderRadius: 20),
                        const SizedBox(height: 16),
                        const Text('LaporPadang', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.white)),
                        const SizedBox(height: 4),
                        Text('Masuk ke akun Anda', style: TextStyle(fontSize: 14, color: AppColors.white.withOpacity(0.9))),
                      ]),
                    ),
                    const SizedBox(height: 48),
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [BoxShadow(color: AppColors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10))],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            style: const TextStyle(color: AppColors.black, fontSize: 15),
                            decoration: InputDecoration(
                              labelText: 'Email',
                              labelStyle: const TextStyle(color: AppColors.darkGray),
                              hintText: 'nama@email.com',
                              hintStyle: const TextStyle(color: AppColors.gray),
                              prefixIcon: const Icon(Icons.email_outlined, color: AppColors.primaryGreen),
                              filled: true,
                              fillColor: AppColors.white,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.lightGray)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.lightGray)),
                              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primaryGreen, width: 2)),
                            ),
                            validator: (v) => (v == null || v.isEmpty) ? 'Email tidak boleh kosong' : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            style: const TextStyle(color: AppColors.black, fontSize: 15),
                            decoration: InputDecoration(
                              labelText: 'Password',
                              labelStyle: const TextStyle(color: AppColors.darkGray),
                              prefixIcon: const Icon(Icons.lock_outline, color: AppColors.primaryGreen),
                              filled: true,
                              fillColor: AppColors.white,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.lightGray)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.lightGray)),
                              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primaryGreen, width: 2)),
                              suffixIcon: IconButton(
                                icon: Icon(_obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: AppColors.gray),
                                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                              ),
                            ),
                            validator: (v) => (v == null || v.isEmpty) ? 'Password tidak boleh kosong' : null,
                          ),
                          const SizedBox(height: 8),
                          Row(children: [
                            Checkbox(
                              value: _rememberMe,
                              onChanged: (v) => setState(() => _rememberMe = v ?? false),
                              activeColor: AppColors.primaryGreen,
                            ),
                            const Text('Ingat Saya', style: TextStyle(fontSize: 14, color: AppColors.darkGray)),
                            const Spacer(),
                            TextButton(
                              onPressed: () {},
                              child: const Text('Lupa Password?', style: TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.w500)),
                            ),
                          ]),
                          const SizedBox(height: 24),
                          Consumer<AuthProvider>(
                            builder: (context, auth, _) => ElevatedButton(
                              onPressed: auth.loading
                                  ? null
                                  : () async {
                                      if (_formKey.currentState!.validate()) {
                                        final ok = await auth.login(
                                          _emailController.text.trim(),
                                          _passwordController.text,
                                        );
                                        if (!mounted) return;
                                        if (ok) {
                                          // Start notification polling for regular users
                                          if (!auth.isAdmin) {
                                            NotificationPollingService().startPolling();
                                          }
                                          
                                          Navigator.pushReplacement(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => auth.isAdmin
                                                  ? const AdminDashboardScreen()
                                                  : const HomeScreen(),
                                            ),
                                          );
                                        } else {
                                          context.showSnackBar(auth.error ?? 'Login gagal', isError: true);
                                        }
                                      }
                                    },
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: auth.loading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                                    )
                                  : const Text('Masuk', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                            ),
                          ),
                        ]),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      const Text('Belum punya akun? ', style: TextStyle(color: AppColors.white)),
                      TextButton(
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const RegisterScreen())),
                        child: const Text('Daftar', style: TextStyle(color: AppColors.white, fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline, decorationColor: AppColors.white)),
                      ),
                    ]),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}