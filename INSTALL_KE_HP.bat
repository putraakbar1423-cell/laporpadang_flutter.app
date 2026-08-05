@echo off
cls
echo =============================================
echo  INSTALL LAPORPADANG KE HP via WiFi
echo =============================================
echo.
echo IP HP: 10.199.6.231
echo.
echo PERSYARATAN:
echo 1. HP dan PC terhubung ke WiFi yang sama
echo 2. HP sudah enable "USB Debugging"
echo 3. HP sudah enable "Wireless debugging" (Android 11+)
echo    atau sudah pernah connect via USB sekali
echo.
pause
echo.

echo [1/6] Checking ADB...
where adb >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] ADB not found!
    echo.
    echo Install ADB dulu:
    echo 1. Download: https://developer.android.com/studio/releases/platform-tools
    echo 2. Extract ke C:\adb
    echo 3. Add C:\adb ke PATH
    echo.
    pause
    exit /b 1
)
echo [OK] ADB found
echo.

echo [2/6] Connecting to HP via WiFi...
echo Connecting to 10.199.6.231:5555...
adb connect 10.199.6.231:5555
timeout /t 2 >nul
echo.

echo [3/6] Checking connection...
adb devices
echo.
echo Apakah HP terlihat di list? (device/connected)
set /p continue="Lanjutkan? (y/n): "
if /i not "%continue%"=="y" (
    echo.
    echo =============================================
    echo  TROUBLESHOOTING - KONEKSI GAGAL
    echo =============================================
    echo.
    echo Cara enable Wireless Debugging:
    echo.
    echo Android 11+:
    echo   Settings ^> Developer Options ^> Wireless Debugging
    echo   ^> Pair device with pairing code
    echo.
    echo Android 10 atau lebih lama:
    echo   1. Hubungkan HP via USB dulu
    echo   2. Jalankan: adb tcpip 5555
    echo   3. Cabut USB
    echo   4. Jalankan script ini lagi
    echo.
    pause
    exit /b 1
)
echo.

echo [4/6] Checking if APK exists...
if not exist "d:\latihan_flutter\padang\laporpadang1\app-debug.apk" (
    echo [ERROR] APK not found!
    echo.
    echo Build APK dulu dengan menjalankan:
    echo   BUILD_DI_C.bat
    echo.
    pause
    exit /b 1
)
echo [OK] APK found
echo.

echo [5/6] Installing APK to phone...
echo This may take 1-2 minutes...
adb -s 10.199.6.231:5555 install -r "d:\latihan_flutter\padang\laporpadang1\app-debug.apk"
echo.

if %errorlevel% equ 0 (
    echo [6/6] Starting app on phone...
    adb -s 10.199.6.231:5555 shell am start -n com.example.laporpadang1/.MainActivity
    echo.
    echo =============================================
    echo  INSTALL SUCCESS!
    echo =============================================
    echo.
    echo App sudah terinstall dan running di HP!
    echo Check HP Anda sekarang.
    echo.
    echo Untuk uninstall:
    echo   adb uninstall com.example.laporpadang1
    echo.
) else (
    echo.
    echo =============================================
    echo  INSTALL FAILED
    echo =============================================
    echo.
    echo Possible issues:
    echo - Connection lost
    echo - Not enough space on phone
    echo - Installation blocked by phone
    echo.
    echo Coba install manual:
    echo 1. Copy APK ke HP
    echo 2. Tap APK file di HP
    echo 3. Allow "Install from Unknown Sources"
    echo.
)
echo.
pause
