@echo off
cls
echo =============================================
echo  BUILD LAPORPADANG DI DRIVE C:
echo =============================================
echo.
echo Icon: LaporPadang (sudah di-set) ✓
echo Backend: http://10.199.6.231:8000/api/v1 ✓
echo Disk D: hanya 1.4GB free - TERLALU KECIL!
echo Disk C: ada 10GB free - AMAN untuk build
echo.
echo Script ini akan:
echo 1. Copy project ke C:\temp\laporpadang1
echo 2. Build di sana
echo 3. Copy APK kembali ke D:
echo.
pause
echo.

echo [1/5] Creating temp folder di C:...
if not exist "C:\temp" (mkdir "C:\temp")
if exist "C:\temp\laporpadang1" (rmdir /s /q "C:\temp\laporpadang1")
echo [OK]
echo.

echo [2/5] Copying project to C:\temp\laporpadang1 ...
echo Ini akan memakan waktu 1-2 menit...
xcopy /E /I /Q /Y "d:\latihan_flutter\padang\laporpadang1" "C:\temp\laporpadang1"
echo [OK]
echo.

echo [3/5] Cleaning cache...
cd /d C:\temp\laporpadang1
call flutter clean
if exist pubspec.lock (del /f /q pubspec.lock)
echo [OK]
echo.

echo [4/5] Getting packages...
call flutter pub get
echo.

echo [5/5] Building APK (di C: drive, aman!)...
call flutter build apk --debug
echo.

if exist "C:\temp\laporpadang1\build\app\outputs\flutter-apk\app-debug.apk" (
    echo.
    echo =============================================
    echo  BUILD SUCCESS!
    echo =============================================
    echo.
    echo [6/6] Copying APK back to D: drive...
    copy "C:\temp\laporpadang1\build\app\outputs\flutter-apk\app-debug.apk" "d:\latihan_flutter\padang\laporpadang1\app-debug.apk"
    echo.
    echo APK saved to:
    echo d:\latihan_flutter\padang\laporpadang1\app-debug.apk
    echo.
    for %%A in ("d:\latihan_flutter\padang\laporpadang1\app-debug.apk") do echo Size: %%~zA bytes
    echo.
    echo =============================================
    echo  INSTALL TO PHONE
    echo =============================================
    echo.
    echo Option 1 - Via USB:
    echo   adb install d:\latihan_flutter\padang\laporpadang1\app-debug.apk
    echo.
    echo Option 2 - Copy APK to phone:
    echo   Copy: d:\latihan_flutter\padang\laporpadang1\app-debug.apk
    echo   Paste ke phone, tap to install
    echo.
    echo Option 3 - Run directly:
    echo   cd C:\temp\laporpadang1
    echo   flutter run
    echo.
    echo =============================================
    echo.
    set /p cleanup="Hapus folder temp di C:? (y/n): "
    if /i "%cleanup%"=="y" (
        rmdir /s /q "C:\temp\laporpadang1"
        echo [OK] Temp folder deleted
    )
) else (
    echo.
    echo =============================================
    echo  BUILD FAILED
    echo =============================================
    echo.
    echo Check error log above.
    echo.
)
echo.
pause
