import 'package:flutter/material.dart';
import 'package:laporpadang1/core/theme/app_colors.dart';
import 'package:laporpadang1/core/widgets/empty_state.dart';
import 'package:laporpadang1/core/widgets/minang_pattern.dart';
import 'package:laporpadang1/core/widgets/report_card.dart';
import 'package:laporpadang1/core/widgets/skeleton_loader.dart';
import 'package:laporpadang1/providers/report_provider.dart';
import 'package:laporpadang1/screens/report_detail_screen.dart';
import 'package:provider/provider.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ScrollController _scroll = ScrollController();

  static const Map<int, String?> _statusMap = {0: null, 1: 'process', 2: 'done', 3: 'rejected'};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;
      final status = _statusMap[_tabController.index];
      context.read<ReportProvider>().loadReports(status: status);
    });
    _scroll.addListener(() {
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 200) {
        context.read<ReportProvider>().loadMore();
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReportProvider>().loadReports();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: const Text('Riwayat Laporan'),
        backgroundColor: AppColors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: AppColors.primaryGreen,
          unselectedLabelColor: AppColors.gray,
          indicatorColor: AppColors.primaryGreen,
          tabs: const [
            Tab(text: 'Semua'),
            Tab(text: 'Diproses'),
            Tab(text: 'Selesai'),
            Tab(text: 'Ditolak'),
          ],
        ),
      ),
      body: Consumer<ReportProvider>(
        builder: (context, prov, _) {
          if (prov.loading) {
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: 4,
              itemBuilder: (_, i) => const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: ReportCardSkeleton(),
              ),
            );
          }
          if (prov.error != null && prov.reports.isEmpty) {
            return ErrorState(onRetry: () => prov.loadReports());
          }
          if (prov.reports.isEmpty) {
            return const EmptyState(
              icon: Icons.inbox_outlined,
              title: 'Belum ada laporan',
              subtitle: 'Laporan yang Anda buat akan muncul di sini.',
            );
          }
          return RefreshIndicator(
            onRefresh: () => prov.loadReports(),
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(16),
              itemCount: prov.reports.length + (prov.hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == prov.reports.length) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                  );
                }
                final r = prov.reports[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ReportCard(
                    report: r,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ReportDetailScreen(reportId: r.id)),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
