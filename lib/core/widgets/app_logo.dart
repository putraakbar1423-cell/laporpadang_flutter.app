import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AppLogo extends StatelessWidget {
  final double size;
  final double borderRadius;
  final bool showShadow;

  const AppLogo({
    super.key,
    this.size = 80,
    this.borderRadius = 20,
    this.showShadow = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: showShadow
            ? [BoxShadow(
                color: AppColors.black.withOpacity(0.15),
                blurRadius: 15,
                offset: const Offset(0, 5),
              )]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: _buildLogo(),
      ),
    );
  }

  Widget _buildLogo() {
    // Coba load gambar, fallback ke icon custom jika gagal
    return Image.asset(
      'assets/icons/laporpadang.png',
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => _iconLogo(),
    );
  }

  // Icon logo elegan sebagai fallback
  Widget _iconLogo() {
    return Container(
      color: AppColors.white,
      padding: EdgeInsets.all(size * 0.1),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size * 0.55,
            height: size * 0.55,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.campaign_rounded,
              color: AppColors.white,
              size: size * 0.32,
            ),
          ),
          SizedBox(height: size * 0.04),
          FittedBox(
            child: Text(
              'LP',
              style: TextStyle(
                fontSize: size * 0.18,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryGreen,
                letterSpacing: 2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
