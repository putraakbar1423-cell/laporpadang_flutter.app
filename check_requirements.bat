@echo off
cls
echo =============================================
echo  CHECKING BUILD REQUIREMENTS
echo =============================================
echo.

echo [1] Checking Java Version...
echo -------------------------------------------
java -version 2>&1 | findstr /i "version"
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Java tidak ditemukan!
    echo Silakan install Java 17 dari:
    echo https://adoptium.net/temurin/releases/?version=17
) else (
    java -version 2>&1 | findstr /i "17\." >nul
    if %ERRORLEVEL% EQU 0 (
        echo [OK] Java 17 terdeteksi!
    ) else (
        echo [WARNING] Java version bukan 17!
        echo AGP 8.7+ membutuhkan Java 17.
        echo Download: https://adoptium.net/temurin/releases/?version=17
    )
)
echo.

echo [2] Checking Flutter...
echo -------------------------------------------
flutter --version 2>&1 | findstr /i "Flutter"
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Flutter tidak ditemukan!
) else (
    echo [OK] Flutter terdeteksi!
)
echo.

echo [3] Checking Android SDK...
echo -------------------------------------------
if exist "%ANDROID_HOME%\platform-tools\adb.exe" (
    echo [OK] Android SDK terdeteksi di: %ANDROID_HOME%
) else if exist "C:\Android\Sdk\platform-tools\adb.exe" (
    echo [OK] Android SDK terdeteksi di: C:\Android\Sdk
) else if exist "%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe" (
    echo [OK] Android SDK terdeteksi di: %LOCALAPPDATA%\Android\Sdk
) else (
    echo [WARNING] Android SDK path tidak terdeteksi!
)
echo.

echo [4] Running Flutter Doctor...
echo -------------------------------------------
flutter doctor -v
echo.

echo =============================================
echo  SUMMARY
echo =============================================
echo.
echo Pastikan semua requirement terpenuhi:
echo - Java 17 (WAJIB untuk AGP 8.7+)
echo - Flutter SDK
echo - Android SDK
echo - Android Studio / VS Code
echo.
echo Jika semua OK, jalankan: quick_fix.bat
echo =============================================
echo.
pause
