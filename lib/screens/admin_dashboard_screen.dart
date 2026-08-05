import 'package:flutter/material.dart';
import 'package:laporpadang1/core/theme/app_colors.dart';
import 'package:laporpadang1/core/utils/extensions.dart';
import 'package:laporpadang1/core/utils/status_helper.dart';
import 'package:laporpadang1/core/widgets/empty_state.dart';
import 'package:laporpadang1/core/widgets/glassmorphism_card.dart';
import 'package:laporpadang1/core/widgets/minang_pattern.dart';
import 'package:laporpadang1/core/widgets/report_card.dart';
import 'package:laporpadang1/core/widgets/skeleton_loader.dart';
import 'package:laporpadang1/models/admin_stats_model.dart';
import 'package:laporpadang1/models/report_model.dart';
import 'package:laporpadang1/screens/history_screen.dart';
import 'package:laporpadang1/screens/report_detail_screen.dart';
import 'package:laporpadang1/services/api_service.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  AdminStatsModel? _data;
  bool _loading = true;
  String? _error;
  String? _statusFilter; // null = semua

  // Palet berulang untuk bar kategori agar tiap bar beda warna.
  static const List<Color> _categoryColors = [
    AppColors.primaryGreen,
    AppColors.emeraldGreen,
    AppColors.warning,
    AppColors.gold,
    AppColors.info,
    AppColors.gray,
    AppColors.lightMaroon,
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _data = await ApiService().getAdminDashboard();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Gagal memuat data dashboard.';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<ReportModel> get _filteredRecent {
    final recent = _data?.recentReports ?? [];
    if (_statusFilter == null) return recent;
    return recent.where((r) => r.status.value == _statusFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: const Text('Dashboard Admin'),
        backgroundColor: AppColors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            tooltip: 'Filter status',
            onPressed: _data == null ? null : _showFilterSheet,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: Stack(
          children: [
            const MinangPattern(opacity: 0.02, color: AppColors.primaryGreen),
            if (_loading)
              _buildLoading(context)
            else if (_error != null && _data == null)
              ErrorState(onRetry: _load)
            else if (_data == null)
              const EmptyState(
                icon: Icons.dashboard_outlined,
                title: 'Tidak ada data',
              )
            else
              _buildContent(context),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // CONTENT
  // ─────────────────────────────────────────────

  Widget _buildContent(BuildContext context) {
    final stats = _data!.statistics;
    final maxCategory = _data!.byCategory.fold<int>(
      0,
      (m, c) => c.count > m ? c.count : m,
    );
    final recent = _filteredRecent;

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Statistics Header
          Stack(
            children: [
              Positioned(
                top: 10,
                left: -30,
                child: RumahGadangOrnament(
                  size: 120,
                  color: AppColors.white,
                  opacity: 0.08,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Statistik Laporan',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 2.2,
                      children: [
                        _buildStatCard('${stats.totalReports}', 'Total', Icons.inventory_2_outlined),
                        _buildStatCard('${stats.newReports}', 'Baru', Icons.fiber_new_outlined),
                        _buildStatCard('${stats.inProgress}', 'Proses', Icons.autorenew_rounded),
                        _buildStatCard('${stats.completed}', 'Selesai', Icons.check_circle_outline),
                        _buildStatCard('${stats.rejected}', 'Ditolak', Icons.cancel_outlined),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Category Statistics
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Laporan per Kategori',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.black),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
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
                  child: _data!.byCategory.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text('Belum ada kategori.', style: TextStyle(color: AppColors.gray)),
                        )
                      : Column(
                          children: List.generate(_data!.byCategory.length, (i) {
                            final c = _data!.byCategory[i];
                            final color = _categoryColors[i % _categoryColors.length];
                            return Padding(
                              padding: EdgeInsets.only(
                                bottom: i < _data!.byCategory.length - 1 ? 12 : 0,
                              ),
                              child: _buildCategoryBar(c.category, c.count, color, maxCategory),
                            );
                          }),
                        ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Recent Reports
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        _statusFilter == null
                            ? 'Laporan Terbaru'
                            : 'Laporan: ${StatusHelper.label(_statusFilter)}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.black),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const HistoryScreen()),
                      ),
                      child: const Text('Lihat Semua'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_statusFilter != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ActionChip(
                      avatar: Icon(Icons.close, size: 16, color: AppColors.gray),
                      label: const Text('Hapus filter'),
                      onPressed: () => setState(() => _statusFilter = null),
                    ),
                  ),
                if (recent.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: EmptyState(
                      icon: Icons.inbox_outlined,
                      title: 'Tidak ada laporan',
                      subtitle: 'Belum ada laporan dengan status ini.',
                    ),
                  )
                else
                  Column(
                    children: recent.map((r) => _buildRecentItem(r)).toList(),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildStatCard(String value, String label, IconData icon) {
    return GlassmorphismCard(
      opacity: 0.2,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: AppColors.white, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.white,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(fontSize: 12, color: AppColors.white.withOpacity(0.9)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryBar(String category, int count, Color color, int max) {
    final value = max > 0 ? count / max : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(category, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.black)),
            Text('$count', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: value,
            backgroundColor: AppColors.lightGray,
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
          ),
        ),
      ],
    );
  }

  Widget _buildRecentItem(ReportModel r) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ReportCard(
              report: r,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ReportDetailScreen(reportId: r.id)),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Ubah Status',
            color: AppColors.primaryGreen,
            onPressed: () => _showStatusSheet(r),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  // SHEETS
  // ─────────────────────────────────────────────

  void _showFilterSheet() {
    final options = <Map<String, String?>>[
      {'value': null, 'label': 'Semua'},
      {'value': 'pending', 'label': 'Menunggu'},
      {'value': 'process', 'label': 'Diproses'},
      {'value': 'done', 'label': 'Selesai'},
      {'value': 'rejected', 'label': 'Ditolak'},
    ];
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Filter Status', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              ...options.map((o) {
                final value = o['value'];
                final selected = _statusFilter == value;
                final meta = value == null ? null : StatusHelper.of(value);
                return ListTile(
                  leading: Icon(
                    value == null ? Icons.list_alt_outlined : meta!.icon,
                    color: value == null ? AppColors.primaryGreen : meta!.color,
                  ),
                  title: Text(o['label']!),
                  trailing: selected ? const Icon(Icons.check, color: AppColors.primaryGreen) : null,
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() => _statusFilter = value);
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  void _showStatusSheet(ReportModel r) {
    final options = ['pending', 'process', 'done', 'rejected'];
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text('Ubah Status Laporan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(
                      r.title,
                      style: const TextStyle(fontSize: 13, color: AppColors.gray),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              ...options.map((value) {
                final meta = StatusHelper.of(value);
                final current = r.status.value == value;
                return ListTile(
                  leading: Icon(meta.icon, color: meta.color),
                  title: Text(meta.label),
                  trailing: current ? const Icon(Icons.check, color: AppColors.primaryGreen) : null,
                  enabled: !current,
                  onTap: () {
                    Navigator.pop(ctx);
                    _updateStatus(r, ReportStatus.fromString(value));
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _updateStatus(ReportModel r, ReportStatus status) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ApiService().updateReportStatus(r.id, status);
      if (!mounted) return;
      await _load();
      if (mounted) context.showSnackBar('Status laporan diperbarui.', isSuccess: true);
    } on ApiException catch (e) {
      if (mounted) messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (mounted) messenger.showSnackBar(const SnackBar(content: Text('Gagal memperbarui status.')));
    }
  }

  // ─────────────────────────────────────────────
  // LOADING
  // ─────────────────────────────────────────────

  Widget _buildLoading(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonLoader(height: 22, width: 160),
                SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: SkeletonLoader(height: 60)),
                    SizedBox(width: 12),
                    Expanded(child: SkeletonLoader(height: 60)),
                  ],
                ),
                SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: SkeletonLoader(height: 60)),
                    SizedBox(width: 12),
                    Expanded(child: SkeletonLoader(height: 60)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: List.generate(
                6,
                (_) => const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: SkeletonLoader(height: 90, width: double.infinity),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
