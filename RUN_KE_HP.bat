@echo off
cls
echo =============================================
echo  RUN LAPORPADANG LANGSUNG KE HP
echo =============================================
echo.
echo Icon: LaporPadang (sudah di-set) ✓
echo IP HP: 10.199.6.231
echo Backend: http://10.199.6.231:8000/api/v1 ✓
echo.
echo PENTING: Pastikan Laravel backend sudah running!
echo   cd d:\latihan_flutter\padang\laporpadang
echo   php artisan serve --host=0.0.0.0 --port=8000
echo.
echo Script ini akan:
echo 1. Copy project ke C:\temp (ada space cukup)
echo 2. Connect ke HP via WiFi
echo 3. Flutter run langsung ke HP
echo.
echo Keuntungan:
echo - Hot reload aktif (perubahan code langsung update)
echo - Bisa lihat log/error realtime
echo - Tidak perlu build APK dulu
echo.
pause
echo.

echo [1/7] Connecting to HP...
adb connect 10.199.6.231:5555
timeout /t 2 >nul
adb devices
echo.

echo [2/7] Creating temp folder...
if not exist "C:\temp" (mkdir "C:\temp")
if exist "C:\temp\laporpadang1" (
    echo Folder sudah ada, skip copy
) else (
    echo [3/7] Copying project to C:\temp...
    echo Ini memakan waktu 1-2 menit...
    xcopy /E /I /Q /Y "d:\latihan_flutter\padang\laporpadang1" "C:\temp\laporpadang1"
)
echo [OK]
echo.

echo [4/7] Cleaning cache...
cd /d C:\temp\laporpadang1
call flutter clean
echo.

echo [5/7] Getting packages...
call flutter pub get
echo.

echo [6/7] Checking device...
flutter devices
echo.

echo [7/7] Running app on phone...
echo.
echo =============================================
echo  APP AKAN RUNNING DI HP
echo =============================================
echo.
echo - Tunggu compilation (2-3 menit pertama kali)
echo - App akan otomatis launch di HP
echo - Press 'r' untuk hot reload
echo - Press 'R' untuk hot restart
echo - Press 'q' untuk quit
echo.
echo Starting...
echo.

flutter run -d 10.199.6.231:5555

echo.
echo =============================================
pause
