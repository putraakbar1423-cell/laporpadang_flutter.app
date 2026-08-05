import 'package:flutter/material.dart';
import 'package:laporpadang1/core/utils/status_helper.dart';

/// Pill status badge driven by a single status string.
class StatusBadge extends StatelessWidget {
  final String? status;
  final bool withIcon;

  const StatusBadge(this.status, {super.key, this.withIcon = true});

  @override
  Widget build(BuildContext context) {
    final meta = StatusHelper.of(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: meta.color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (withIcon) ...[
            Icon(meta.icon, size: 14, color: meta.color),
            const SizedBox(width: 5),
          ],
          Text(
            meta.label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: meta.color,
            ),
          ),
        ],
      ),
    );
  }
}
