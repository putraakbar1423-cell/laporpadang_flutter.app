import 'package:flutter/material.dart';
import 'package:laporpadang1/core/theme/app_colors.dart';
import 'package:laporpadang1/core/utils/image_helper.dart';
import 'package:laporpadang1/core/widgets/minang_pattern.dart';
import 'package:laporpadang1/providers/auth_provider.dart';
import 'package:laporpadang1/screens/contact_screen.dart';
import 'package:laporpadang1/screens/login_screen.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final stat = user?.statistics;
    return Scaffold(
      body: Stack(
        children: [
          // Background Header
          Container(
            height: 280,
            decoration: const BoxDecoration(
              gradient: AppColors.primaryGradient,
            ),
          ),
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 280,
            child: MinangPattern(opacity: 0.08, color: AppColors.white),
          ),
          
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        // Avatar
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.black.withOpacity(0.2),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: user?.avatar != null
                            ? ClipOval(
                                child: Image.network(
                                    ImageHelper.getFullImageUrl(user!.avatar!),
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        const Icon(Icons.person, size: 50, color: AppColors.primaryGreen)),
                              )
                            : const Icon(Icons.person, size: 50, color: AppColors.primaryGreen),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          user?.name ?? 'Warga Padang',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user?.email ?? '',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.white.withOpacity(0.9),
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Stats
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildStatItem('${stat?.totalReports ?? 0}', 'Laporan'),
                            Container(
                              width: 1,
                              height: 40,
                              color: AppColors.white.withOpacity(0.3),
                            ),
                            _buildStatItem('${stat?.inProgress ?? 0}', 'Diproses'),
                            Container(
                              width: 1,
                              height: 40,
                              color: AppColors.white.withOpacity(0.3),
                            ),
                            _buildStatItem('${stat?.completed ?? 0}', 'Selesai'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  // Menu Items
                  Container(
                    margin: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _buildMenuItem(
                          Icons.person_outline,
                          'Edit Profil',
                          () {},
                        ),
                        const Divider(height: 1),
                        _buildMenuItem(
                          Icons.notifications_outlined,
                          'Notifikasi',
                          () {},
                        ),
                        const Divider(height: 1),
                        _buildMenuItem(
                          Icons.lock_outline,
                          'Ubah Password',
                          () {},
                        ),
                        const Divider(height: 1),
                        _buildMenuItem(
                          Icons.language_outlined,
                          'Bahasa',
                          () {},
                        ),
                        const Divider(height: 1),
                        _buildMenuItem(
                          Icons.help_outline,
                          'Bantuan',
                          () {},
                        ),
                        const Divider(height: 1),
                        _buildMenuItem(
                          Icons.phone_outlined,
                          'Hubungi Kami',
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ContactScreen(),
                              ),
                            );
                          },
                        ),
                        const Divider(height: 1),
                        _buildMenuItem(
                          Icons.info_outline,
                          'Tentang Aplikasi',
                          () {},
                        ),
                      ],
                    ),
                  ),
                  
                  // Logout Button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: OutlinedButton.icon(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            title: const Text('Keluar'),
                            content: const Text('Apakah Anda yakin ingin keluar?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Batal'),
                              ),
                              ElevatedButton(
                                onPressed: () async {
                                  final navigator = Navigator.of(context);
                                  await context.read<AuthProvider>().logout();
                                  navigator.pushAndRemoveUntil(
                                    MaterialPageRoute(
                                      builder: (context) => const LoginScreen(),
                                    ),
                                    (route) => false,
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.error,
                                ),
                                child: const Text('Keluar'),
                              ),
                            ],
                          ),
                        );
                      },
                      icon: const Icon(Icons.logout),
                      label: const Text('Keluar'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Version
                  Text(
                    'LaporPadang v1.0.0',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.gray,
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: AppColors.white.withOpacity(0.9),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primaryGreen.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppColors.primaryGreen, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        color: AppColors.gray,
      ),
      onTap: onTap,
    );
  }
}
