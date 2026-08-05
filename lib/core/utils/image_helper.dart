/// Helper untuk handle image URL dari backend
class ImageHelper {
  // Base URL backend (sama dengan ApiService)
  static const String _baseUrl = 'http://10.123.255.231:8000';

  /// Convert relative path ke full URL
  /// 
  /// Input: 
  /// - "/storage/reports/image.jpg" 
  /// - "storage/reports/image.jpg"
  /// - "http://example.com/image.jpg" (sudah full URL)
  /// 
  /// Output: "http://10.63.255.231:8000/storage/reports/image.jpg"
  static String getFullImageUrl(String path) {
    // Jika sudah full URL (http/https), return as is
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }

    // Remove leading slash jika ada
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;

    // Combine dengan base URL
    return '$_baseUrl/$cleanPath';
  }

  /// Convert list of paths ke full URLs
  static List<String> getFullImageUrls(List<String> paths) {
    return paths.map((path) => getFullImageUrl(path)).toList();
  }

  /// Placeholder image URL (jika gambar tidak ada)
  static String get placeholder => 'assets/images/placeholder.png';
}
