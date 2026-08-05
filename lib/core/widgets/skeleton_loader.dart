import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Shimmer skeleton used while loading lists / content.
class SkeletonLoader extends StatelessWidget {
  final double? height;
  final double? width;
  final double radius;

  const SkeletonLoader({super.key, this.height, this.width, this.radius = 12});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
      highlightColor: isDark ? Colors.grey.shade700 : Colors.grey.shade100,
      child: Container(
        height: height ?? 16,
        width: width,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}

/// A skeleton placeholder mimicking a [ReportCard] for loading states.
class ReportCardSkeleton extends StatelessWidget {
  const ReportCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade900 : Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonLoader(height: 130, radius: 20, width: double.infinity),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Row(
                  children: [
                    SkeletonLoader(width: 90, height: 24),
                    Spacer(),
                    SkeletonLoader(width: 70, height: 24),
                  ],
                ),
                SizedBox(height: 12),
                SkeletonLoader(height: 16, width: double.infinity),
                SizedBox(height: 8),
                SkeletonLoader(height: 16, width: 200),
                SizedBox(height: 12),
                SkeletonLoader(height: 12, width: 150),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
