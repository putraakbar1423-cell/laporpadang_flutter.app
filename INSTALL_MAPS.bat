@echo off
cls
echo =============================================
echo  INSTALL FLUTTER MAP - LAPORPADANG
echo =============================================
echo.

cd /d d:\latihan_flutter\padang\laporpadang1

echo Menambahkan fitur MAPS ke aplikasi LaporPadang
echo.
echo Plugin yang akan diinstall:
echo   - flutter_map ^7.0.2 (OpenStreetMap)
echo   - latlong2 ^0.9.1 (Koordinat GPS)
echo   - geolocator ^13.0.2 (Lokasi user)
echo.
echo Fitur yang ditambahkan:
echo   ✓ Pilih lokasi di peta saat buat laporan
echo   ✓ Lihat semua laporan di peta
echo   ✓ GPS/Current location
echo   ✓ Marker dengan warna status
echo   ✓ Detail laporan dari marker
echo.
pause
echo.

echo [1/4] Flutter clean...
call flutter clean
if %errorlevel% neq 0 (
    echo [ERROR] Flutter clean failed!
    pause
    exit /b 1
)
echo.

echo [2/4] Install dependencies...
call flutter pub get
if %errorlevel% neq 0 (
    echo [ERROR] Flutter pub get failed!
    pause
    exit /b 1
)
echo.

echo [3/4] Check for issues...
call flutter doctor
echo.

echo [4/4] Verify packages installed...
call flutter pub deps | findstr /i "flutter_map latlong2 geolocator"
echo.

echo =============================================
echo  INSTALLATION COMPLETE!
echo =============================================
echo.
echo ✓ Flutter Map installed
echo ✓ Dependencies resolved
echo.
echo =============================================
echo  FILES CREATED
echo =============================================
echo.
echo New screens:
echo   - lib\screens\map_picker_screen.dart
echo   - lib\screens\reports_map_screen.dart
echo.
echo Updated files:
echo   - pubspec.yaml (added dependencies)
echo   - lib\screens\create_report_screen.dart (enable map picker)
echo   - lib\screens\home_screen.dart (add map menu)
echo.
echo =============================================
echo  NEXT STEPS
echo =============================================
echo.
echo 1. Build APK:
echo    BUILD_DI_C.bat
echo.
echo 2. Install to phone:
echo    RUN_KE_HP.bat
echo.
echo 3. Test features:
echo    a) Buat Laporan -^> Tap "Pilih di Peta"
echo    b) Home -^> Tap "Peta Laporan"
echo.
echo =============================================
echo  FEATURES
echo =============================================
echo.
echo MAP PICKER (Create Report):
echo   - Tap di peta untuk pilih lokasi
echo   - Tap GPS button untuk current location
echo   - Shows latitude/longitude
echo   - Save koordinat ke laporan
echo.
echo REPORTS MAP VIEW (Home Screen):
echo   - Lihat semua laporan di peta
echo   - Marker warna berdasarkan status:
echo     * Kuning: Pending
echo     * Biru: Diproses
echo     * Hijau: Selesai
echo     * Merah: Ditolak
echo   - Tap marker untuk lihat detail
echo   - Tap "Lihat Detail" untuk buka laporan
echo.
echo GPS PERMISSION:
echo   - Automatic request saat buka map
echo   - Allow/Deny di dialog Android
echo   - Dapat diubah di Settings -^> Apps -^> LaporPadang -^> Permissions
echo.
echo =============================================
echo  TROUBLESHOOTING
echo =============================================
echo.
echo Q: Build error "Gradle sync failed"?
echo A: Run: flutter clean, then flutter pub get
echo.
echo Q: Map tidak muncul, layar putih?
echo A: Check internet connection (tiles dari OpenStreetMap)
echo.
echo Q: GPS button tidak jalan?
echo A: Enable Location di phone settings
echo.
echo Q: Permission denied?
echo A: Grant location permission di app settings
echo.
echo Q: Marker tidak muncul?
echo A: Check laporan punya latitude/longitude
echo    (laporan lama mungkin belum ada koordinat)
echo.
echo =============================================
echo.
echo Ready to build!
echo Run: BUILD_DI_C.bat
echo.
pause
