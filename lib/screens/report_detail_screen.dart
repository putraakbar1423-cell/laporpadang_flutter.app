import 'package:flutter/material.dart';
import 'package:laporpadang1/core/theme/app_colors.dart';
import 'package:laporpadang1/core/utils/extensions.dart';
import 'package:laporpadang1/core/utils/status_helper.dart';
import 'package:laporpadang1/core/utils/image_helper.dart';
import 'package:laporpadang1/core/widgets/empty_state.dart';
import 'package:laporpadang1/core/widgets/minang_pattern.dart';
import 'package:laporpadang1/core/widgets/skeleton_loader.dart';
import 'package:laporpadang1/models/report_model.dart';
import 'package:laporpadang1/services/api_service.dart';
import 'package:laporpadang1/screens/contact_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class ReportDetailScreen extends StatefulWidget {
  final String reportId;
  const ReportDetailScreen({super.key, required this.reportId});

  @override
  State<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends State<ReportDetailScreen> {
  ReportModel? _report;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    try {
      _report = await ApiService().getReportById(widget.reportId);
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Gagal memuat detail laporan.';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return _buildLoading(context);
    if (_error != null && _report == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Laporan')),
        body: ErrorState(onRetry: _fetch),
      );
    }
    if (_report == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Laporan')),
        body: const EmptyState(icon: Icons.search_off, title: 'Laporan tidak ditemukan'),
      );
    }
    return _buildContent(context, _report!);
  }

  Widget _buildLoading(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const MinangPattern(opacity: 0.02, color: AppColors.primaryGreen),
          CustomScrollView(
            slivers: [
              const SliverAppBar(
                expandedHeight: 250,
                pinned: true,
                backgroundColor: AppColors.primaryGreen,
                flexibleSpace: FlexibleSpaceBar(
                  background: DecoratedBox(
                    decoration: BoxDecoration(gradient: AppColors.primaryGradient),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonLoader(height: 28, width: 200),
                      SizedBox(height: 16),
                      SkeletonLoader(height: 80, width: double.infinity),
                      SizedBox(height: 16),
                      SkeletonLoader(height: 120, width: double.infinity),
                      SizedBox(height: 16),
                      SkeletonLoader(height: 200, width: double.infinity),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, ReportModel r) {
    final meta = StatusHelper.of(r.status.value);
    final hasImage = r.images.isNotEmpty;
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: Stack(
        children: [
          const MinangPattern(opacity: 0.02, color: AppColors.primaryGreen),
          Positioned(top: 100, right: -40, child: RumahGadangOrnament(size: 140, color: AppColors.primaryGreen, opacity: 0.04)),
          CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 250,
                pinned: true,
                backgroundColor: AppColors.primaryGreen,
                flexibleSpace: FlexibleSpaceBar(
                  background: hasImage
                      ? Image.network(
                          ImageHelper.getFullImageUrl(r.images.first), 
                          fit: BoxFit.cover, 
                          errorBuilder: (_, __, ___) => _bgImage,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              color: AppColors.primaryGreen.withOpacity(0.3),
                              child: Center(child: CircularProgressIndicator(color: AppColors.white)),
                            );
                          },
                        )
                      : _bgImage,
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(color: meta.color.withOpacity(0.12), borderRadius: BorderRadius.circular(20)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(meta.icon, size: 16, color: meta.color),
                            const SizedBox(width: 8),
                            Text(meta.label, style: TextStyle(color: meta.color, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(r.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.black)),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: AppColors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
                        ),
                        child: Column(
                          children: [
                            _buildInfoRow(Icons.category_outlined, 'Kategori', r.category),
                            const Divider(height: 24),
                            _buildInfoRow(Icons.location_on_outlined, 'Lokasi', r.location),
                            const Divider(height: 24),
                            _buildInfoRow(Icons.access_time_rounded, 'Dilaporkan', r.createdAt.formatted),
                            const Divider(height: 24),
                            _buildInfoRow(Icons.person_outline, 'Pelapor', r.reporter?.name ?? 'Anonim'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text('Deskripsi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.black)),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: AppColors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
                        ),
                        child: Text(r.description, style: const TextStyle(fontSize: 14, color: AppColors.darkGray, height: 1.6)),
                      ),
                      
                      // Catatan Admin Section
                      if (r.adminNotes != null && r.adminNotes!.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        const Text('💬 Catatan Admin', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.black)),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF3E0), // Light orange background
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.warning.withOpacity(0.3), width: 2),
                            boxShadow: [BoxShadow(color: AppColors.warning.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppColors.warning,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(Icons.admin_panel_settings, color: Colors.white, size: 20),
                                  ),
                                  const SizedBox(width: 12),
                                  const Expanded(
                                    child: Text(
                                      'Pesan dari Admin',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.darkGray,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  r.adminNotes!,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppColors.darkGray,
                                    height: 1.6,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      const Text('Timeline Proses', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.black)),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: AppColors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
                        ),
                        child: _buildTimeline(r),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                // Share functionality
                                _showShareDialog(context, r);
                              },
                              icon: const Icon(Icons.share_outlined),
                              label: const Text('Bagikan'),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                side: const BorderSide(color: AppColors.primaryGreen),
                                foregroundColor: AppColors.primaryGreen,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                // Contact functionality - show options
                                _showContactOptions(context);
                              },
                              icon: const Icon(Icons.chat_outlined),
                              label: const Text('Hubungi'),
                              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget get _bgImage => Container(
        decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
        child: const Center(child: Icon(Icons.image_outlined, size: 80, color: AppColors.white)),
      );

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: AppColors.primaryGreen.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, size: 20, color: AppColors.primaryGreen),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: AppColors.gray)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.black)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimeline(ReportModel r) {
    if (r.status.value == 'rejected') {
      return _timelineItem('Laporan Ditolak', r.adminNotes ?? 'Ditolak oleh admin', true, false, color: AppColors.error);
    }
    final reached = StatusHelper.reachedIndex(r.status.value);
    final steps = [
      ('Laporan Dibuat', r.createdAt.formatted),
      ('Diverifikasi & Diproses', r.status.value == 'pending' ? 'Menunggu verifikasi' : r.updatedAt.formatted),
      ('Selesai', r.status.value == 'done' ? r.updatedAt.formatted : 'Dalam perbaikan'),
    ];
    return Column(
      children: List.generate(steps.length, (i) {
        final done = i <= reached;
        final showLine = i < steps.length - 1;
        return _timelineItem(steps[i].$1, steps[i].$2, done, showLine);
      }),
    );
  }

  Widget _timelineItem(String title, String time, bool isCompleted, bool showLine, {Color? color}) {
    final c = color ?? (isCompleted ? AppColors.primaryGreen : AppColors.lightGray);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(color: c, shape: BoxShape.circle),
              child: isCompleted ? const Icon(Icons.check, size: 16, color: AppColors.white) : null,
            ),
            if (showLine) Container(width: 2, height: 40, color: c),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: isCompleted ? AppColors.black : AppColors.gray)),
                const SizedBox(height: 2),
                Text(time, style: const TextStyle(fontSize: 12, color: AppColors.gray)),
              ],
            ),
          ),
        ),
      ],
    );
  }
  
  void _showContactOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Text(
              'Hubungi Admin',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Pilih metode untuk menghubungi admin',
              style: TextStyle(color: AppColors.gray),
            ),
            const SizedBox(height: 24),
            _buildContactOption(
              context,
              icon: Icons.phone,
              title: 'Telepon',
              subtitle: '0751-123456',
              color: AppColors.info,
              onTap: () {
                Navigator.pop(context);
                _launchPhone('0751123456');
              },
            ),
            const SizedBox(height: 12),
            _buildContactOption(
              context,
              icon: Icons.chat,
              title: 'WhatsApp',
              subtitle: '+62 811-1111-1111',
              color: AppColors.success,
              onTap: () {
                Navigator.pop(context);
                _launchWhatsApp('6281111111111');
              },
            ),
            const SizedBox(height: 12),
            _buildContactOption(
              context,
              icon: Icons.email,
              title: 'Email',
              subtitle: 'admin@laporpadang.id',
              color: AppColors.error,
              onTap: () {
                Navigator.pop(context);
                _launchEmail('admin@laporpadang.id');
              },
            ),
            const SizedBox(height: 12),
            _buildContactOption(
              context,
              icon: Icons.info_outline,
              title: 'Halaman Kontak',
              subtitle: 'Lihat info lengkap',
              color: AppColors.primaryGreen,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ContactScreen()),
                );
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
  
  Widget _buildContactOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16, color: color),
          ],
        ),
      ),
    );
  }
  
  Future<void> _launchPhone(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak dapat membuka aplikasi telepon')),
        );
      }
    }
  }

  Future<void> _launchWhatsApp(String phoneNumber) async {
    final Uri whatsappUri = Uri.parse('https://wa.me/$phoneNumber');
    if (await canLaunchUrl(whatsappUri)) {
      await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak dapat membuka WhatsApp')),
        );
      }
    }
  }

  Future<void> _launchEmail(String email) async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: {
        'subject': 'Pertanyaan tentang Laporan #${_report?.id ?? ''}',
      },
    );
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak dapat membuka aplikasi email')),
        );
      }
    }
  }
  
  void _showShareDialog(BuildContext context, ReportModel report) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Bagikan Laporan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ID Laporan: #${report.id}'),
            const SizedBox(height: 8),
            Text('${report.title}\n${report.location}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}
