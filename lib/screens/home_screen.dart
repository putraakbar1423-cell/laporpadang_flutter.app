import 'package:flutter/material.dart';
import 'package:laporpadang1/core/constants/app_constants.dart';
import 'package:laporpadang1/core/theme/app_colors.dart';
import 'package:laporpadang1/core/utils/image_helper.dart';
import 'package:laporpadang1/core/widgets/app_bottom_nav.dart';
import 'package:laporpadang1/core/widgets/empty_state.dart';
import 'package:laporpadang1/core/widgets/minang_pattern.dart';
import 'package:laporpadang1/core/widgets/report_card.dart';
import 'package:laporpadang1/core/widgets/skeleton_loader.dart';
import 'package:laporpadang1/core/widgets/glassmorphism_card.dart';
import 'package:laporpadang1/providers/auth_provider.dart';
import 'package:laporpadang1/providers/report_provider.dart';
import 'package:laporpadang1/screens/create_report_screen.dart';
import 'package:laporpadang1/screens/history_screen.dart';
import 'package:laporpadang1/screens/login_screen.dart';
import 'package:laporpadang1/screens/notification_screen.dart';
import 'package:laporpadang1/screens/profile_screen.dart';
import 'package:laporpadang1/screens/report_detail_screen.dart';
import 'package:laporpadang1/screens/reports_map_screen.dart';  // NEW - Map view
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReportProvider>().loadReports();
      context.read<ReportProvider>().loadCategories();
      context.read<AuthProvider>().refreshProfile();
    });
  }

  void _onNavTap(int index) {
    if (index == 2) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateReportScreen()));
      return;
    }
    if (index == 1) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen()));
      return;
    }
    if (index == 3) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationScreen()));
      return;
    }
    if (index == 4) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
      return;
    }
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: const HomePage(),
      bottomNavigationBar: Consumer<ReportProvider>(
        builder: (context, _, __) => AppBottomNav(
          currentIndex: _selectedIndex,
          onTap: _onNavTap,
        ),
      ),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CreateReportScreen()),
              ),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Buat Laporan', style: TextStyle(fontWeight: FontWeight.w600)),
              backgroundColor: AppColors.primaryGreen,
              elevation: 4,
            )
          : null,
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final reportProv = context.watch<ReportProvider>();
    final user = auth.user;

    return Stack(
      children: [
        Container(decoration: const BoxDecoration(gradient: AppColors.primaryGradient)),
        const MinangPattern(opacity: 0.05, color: AppColors.white),
        SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildHeader(context, user)),
              SliverToBoxAdapter(child: _buildSearchBar(reportProv)),
              SliverToBoxAdapter(
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppColors.offWhite,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(28),
                      topRight: Radius.circular(28),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      _buildQuickActions(context),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: Divider(height: 1),
                      ),
                      _buildCategorySection(reportProv),
                      _buildRecentSection(context, reportProv),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, user) {
    final name = user?.name.split(' ').first ?? 'Warga';
    final stat = user?.statistics;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.location_on_rounded, color: AppColors.white, size: 14),
                        const SizedBox(width: 4),
                        Text(AppConstants.cityName,
                            style: TextStyle(fontSize: 12, color: AppColors.white.withOpacity(0.85))),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text('Selamat Datang,', style: TextStyle(fontSize: 13, color: AppColors.white)),
                    Text('$name 👋',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.white)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.white.withOpacity(0.4), width: 2),
                  ),
                  child: user?.avatar != null
                      ? ClipOval(
                          child: Image.network(
                              ImageHelper.getFullImageUrl(user!.avatar!),
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(Icons.person_rounded, color: AppColors.white, size: 24)))
                      : const Icon(Icons.person_rounded, color: AppColors.white, size: 24),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildStatCard('${stat?.totalReports ?? 0}', 'Total', Icons.summarize_outlined),
              const SizedBox(width: 10),
              _buildStatCard('${stat?.inProgress ?? 0}', 'Diproses', Icons.hourglass_bottom_rounded),
              const SizedBox(width: 10),
              _buildStatCard('${stat?.completed ?? 0}', 'Selesai', Icons.check_circle_outline_rounded),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildStatCard(String value, String label, IconData icon) {
    return Expanded(
      child: GlassmorphismCard(
        opacity: 0.18,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            Icon(icon, color: AppColors.white, size: 20),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.white)),
            const SizedBox(height: 2),
            Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: AppColors.white.withOpacity(0.9))),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(ReportProvider reportProv) {
    final controller = TextEditingController();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: AppColors.black.withOpacity(0.12), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Row(
          children: [
            const SizedBox(width: 14),
            const Icon(Icons.search_rounded, color: AppColors.gray, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: controller,
                decoration: const InputDecoration(
                  hintText: 'Cari laporan, kategori...',
                  hintStyle: TextStyle(fontSize: 14, color: AppColors.gray),
                  border: InputBorder.none,
                  isDense: true,
                ),
                style: const TextStyle(fontSize: 14),
                onSubmitted: (v) => reportProv.loadReports(search: v.trim().isNotEmpty ? v.trim() : null),
              ),
            ),
            GestureDetector(
              onTap: () => reportProv.loadReports(search: controller.text.trim().isNotEmpty ? controller.text.trim() : null),
              child: Container(
                margin: const EdgeInsets.all(6),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: AppColors.primaryGreen, borderRadius: BorderRadius.circular(10)),
                child: const Text('Cari', style: TextStyle(color: AppColors.white, fontSize: 12, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildActionButton(icon: Icons.add_circle_rounded, label: 'Buat\nLaporan', color: AppColors.primaryGreen,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateReportScreen()))),
          _buildActionButton(icon: Icons.history_rounded, label: 'Riwayat\nSaya', color: AppColors.info,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen()))),
          _buildActionButton(icon: Icons.map_outlined, label: 'Peta\nLaporan', color: AppColors.warning,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportsMapScreen()))),
          _buildActionButton(icon: Icons.help_outline_rounded, label: 'Pusat\nBantuan', color: AppColors.emeraldGreen, onTap: () {}),
        ],
      ),
    );
  }

  Widget _buildActionButton({required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: color.withOpacity(0.25)),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 6),
          Text(label, textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.darkGray, height: 1.3)),
        ],
      ),
    );
  }

  Widget _buildCategorySection(ReportProvider reportProv) {
    final categories = reportProv.categories;
    final items = [const _CatChip(name: 'Semua', icon: Icons.grid_view_rounded), ...categories.map((c) => _CatChip(name: c.name, icon: Icons.category_outlined))];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 14),
          child: Text('Kategori Laporan', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.black)),
        ),
        if (reportProv.loadingCategories)
          const SizedBox(height: 88, child: Center(child: CircularProgressIndicator(strokeWidth: 2)))
        else
          SizedBox(
            height: 88,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final cat = items[index];
                final isAll = cat.name == 'Semua';
                final isSelected = isAll ? _selectedCategory == null : _selectedCategory == cat.name;
                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedCategory = isAll ? null : cat.name);
                    reportProv.loadReports(category: isAll ? null : cat.name);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primaryGreen : AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: isSelected ? AppColors.primaryGreen : AppColors.lightGray, width: 1.5),
                      boxShadow: [BoxShadow(color: isSelected ? AppColors.primaryGreen.withOpacity(0.3) : AppColors.black.withOpacity(0.05), blurRadius: isSelected ? 10 : 6, offset: const Offset(0, 3))],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(cat.icon, size: 24, color: isSelected ? AppColors.white : AppColors.primaryGreen),
                        const SizedBox(height: 5),
                        Text(cat.name, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: isSelected ? AppColors.white : AppColors.darkGray)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        const SizedBox(height: 4),
      ],
    );
  }

  Widget _buildRecentSection(BuildContext context, ReportProvider reportProv) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 8, 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_selectedCategory == null ? 'Laporan Terbaru' : 'Kategori: $_selectedCategory',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.black)),
              TextButton.icon(
                onPressed: () => reportProv.loadReports(),
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Segarkan'),
                style: TextButton.styleFrom(foregroundColor: AppColors.primaryGreen, padding: EdgeInsets.zero, textStyle: const TextStyle(fontSize: 13)),
              ),
            ],
          ),
        ),
        if (reportProv.loading)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Column(children: [ReportCardSkeleton(), SizedBox(height: 12), ReportCardSkeleton()]),
          )
        else if (reportProv.error != null && reportProv.reports.isEmpty)
          const ErrorState()
        else if (reportProv.reports.isEmpty)
          const EmptyState(
            icon: Icons.inbox_outlined,
            title: 'Belum ada laporan',
            subtitle: 'Jadilah yang pertama melaporkan masalah di sekitar Anda.',
          )
        else
          ...reportProv.reports.map(
            (r) => Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: ReportCard(
                report: r,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ReportDetailScreen(reportId: r.id))),
              ),
            ),
          ),
      ],
    );
  }
}

class _CatChip {
  final String name;
  final IconData icon;
  const _CatChip({required this.name, required this.icon});
}
