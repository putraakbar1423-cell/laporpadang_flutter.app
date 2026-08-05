@echo off
cls
echo =============================================
echo  GANTI ICON LAPORPADANG
echo =============================================
echo.
echo Icon yang akan digunakan:
echo assets\icons\laporpadang.png
echo.
echo Script ini akan:
echo 1. Install flutter_launcher_icons
echo 2. Generate icon untuk berbagai ukuran
echo 3. Update AndroidManifest.xml
echo 4. Icon akan muncul setelah build ulang
echo.
pause
echo.

cd /d d:\latihan_flutter\padang\laporpadang1

echo [1/4] Flutter pub get (install flutter_launcher_icons)...
call flutter pub get
echo.

echo [2/4] Generate launcher icons...
call dart run flutter_launcher_icons
echo.

echo [3/4] Checking generated icons...
if exist "android\app\src\main\res\mipmap-hdpi\ic_launcher.png" (
    echo [OK] Icons generated successfully!
    echo.
    echo Generated files:
    dir /B android\app\src\main\res\mipmap-*\ic_launcher.png
) else (
    echo [ERROR] Icon generation failed!
    echo.
    echo Possible issues:
    echo - Icon file not found: assets\icons\laporpadang.png
    echo - Icon resolution too small (min 512x512 recommended)
    echo.
    pause
    exit /b 1
)
echo.

echo [4/4] Icon configuration done!
echo.
echo =============================================
echo  ICON BERHASIL DIGANTI!
echo =============================================
echo.
echo Icon baru akan muncul setelah:
echo 1. Build ulang APK:
echo    BUILD_DI_C.bat
echo    atau
echo    RUN_KE_HP.bat
echo.
echo 2. Install ke HP
echo.
echo 3. Icon LaporPadang akan muncul di home screen!
echo.
echo Note: Jika icon lama masih muncul:
echo - Uninstall app lama dulu
echo - Clear app cache di HP
echo - Restart HP (optional)
echo.
pause
