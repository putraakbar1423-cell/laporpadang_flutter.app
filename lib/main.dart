import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:laporpadang1/core/theme/app_theme.dart';
import 'package:laporpadang1/providers/auth_provider.dart';
import 'package:laporpadang1/providers/report_provider.dart';
import 'package:laporpadang1/screens/splash_screen.dart';
import 'package:laporpadang1/services/notification_service.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize notification service
  await NotificationService().initialize();

  // Set status bar style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const LaporPadangApp());
}

class LaporPadangApp extends StatelessWidget {
  const LaporPadangApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ReportProvider()),
      ],
      child: MaterialApp(
        title: 'LaporPadang',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        // Default ke light agar identitas brand hijau+emas konsisten.
        // Pengguna tetap bisa mengaktifkan dark mode dari Pengaturan (Profil).
        themeMode: ThemeMode.light,
        home: const SplashScreen(),
      ),
    );
  }
}

