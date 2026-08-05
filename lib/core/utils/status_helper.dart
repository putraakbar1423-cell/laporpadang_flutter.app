import 'package:flutter/material.dart';
import 'package:laporpadang1/core/theme/app_colors.dart';

/// Single source of truth for report status → label / color / icon.
/// Backend uses: pending, process, done, rejected.
/// UI labels (Bahasa, public-service tone):
class StatusHelper {
  static Map<String, _StatusMeta> get _map => {
        'pending': const _StatusMeta(
          label: 'Menunggu',
          color: AppColors.info,
          icon: Icons.hourglass_empty_rounded,
        ),
        'process': const _StatusMeta(
          label: 'Diproses',
          color: AppColors.warning,
          icon: Icons.autorenew_rounded,
        ),
        'done': const _StatusMeta(
          label: 'Selesai',
          color: AppColors.success,
          icon: Icons.check_circle_rounded,
        ),
        'rejected': const _StatusMeta(
          label: 'Ditolak',
          color: AppColors.error,
          icon: Icons.cancel_rounded,
        ),
      };

  static _StatusMeta of(String? status) {
    final key = (status ?? 'pending').toLowerCase();
    return _map[key] ?? _map['pending']!;
  }

  static String label(String? status) => of(status).label;
  static Color color(String? status) => of(status).color;
  static IconData icon(String? status) => of(status).icon;

  /// Ordered steps for a package-style tracking timeline.
  /// Each report passes through these stages; we mark the ones already
  /// reached based on the current status.
  static List<String> get timelineOrder =>
      ['pending', 'process', 'done'];

  /// Index of the furthest step reached for a given status.
  static int reachedIndex(String? status) {
    switch ((status ?? 'pending').toLowerCase()) {
      case 'pending':
        return 0;
      case 'process':
        return 1;
      case 'done':
        return 2;
      case 'rejected':
        return 0; // rejected breaks the happy path
      default:
        return 0;
    }
  }
}

class _StatusMeta {
  final String label;
  final Color color;
  final IconData icon;
  const _StatusMeta({required this.label, required this.color, required this.icon});
}
