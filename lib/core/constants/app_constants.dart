/// Centralized design tokens & app-wide constants.
/// Keeps spacing, radius, duration, and asset paths consistent across
/// the whole LaporPadang UI (Smart City / Public Service grade).
class AppConstants {
  // ── Spacing ─────────────────────────────────────────────
  static const double paddingXs = 4;
  static const double paddingSm = 8;
  static const double paddingMd = 12;
  static const double padding = 16; // base padding
  static const double paddingLg = 20;
  static const double paddingXl = 24;

  // ── Radius (Material 3) ─────────────────────────────────
  static const double radiusSm = 12;
  static const double radiusMd = 16;
  static const double radiusLg = 20; // cards
  static const double radiusXl = 28;

  // ── Elevation ───────────────────────────────────────────
  static const double elevation = 2;

  // ── Animation durations ─────────────────────────────────
  static const Duration durFast = Duration(milliseconds: 180);
  static const Duration durMed = Duration(milliseconds: 300);
  static const Duration durSlow = Duration(milliseconds: 500);

  // ── Pagination ──────────────────────────────────────────
  static const int pageSize = 10;

  // ── Asset paths ─────────────────────────────────────────
  static const String logoIcon = 'assets/icons/laporpadang.png';
  static const String logoPattern = 'assets/patterns/';

  // ── App metadata ────────────────────────────────────────
  static const String appName = 'LaporPadang';
  static const String cityName = 'Kota Padang';

  // ── Emergency contacts (public service) ─────────────────
  static const List<Map<String, String>> emergencyContacts = [
    {'name': 'Call Center 112', 'phone': '112', 'desc': 'Layanan Darurat Terpadu'},
    {'name': 'Damkar', 'phone': '113', 'desc': 'Pemadam Kebakaran'},
    {'name': 'Polresta Padang', 'phone': '110', 'desc': 'Kepolisian'},
    {'name': 'BPBD Padang', 'phone': '0671-12345', 'desc': 'Bencana & Tanggap Darurat'},
  ];
}
