@echo off
cls
echo =============================================
echo  LAPORPADANG - FINAL BUILD
echo =============================================
echo.
echo FITUR YANG DINONAKTIFKAN:
echo - speech_to_text (incompatible dengan Gradle)
echo - google_maps_flutter (Kotlin version conflict)
echo.
echo GRADLE UPDATE:
echo - Gradle: 8.10.2 -^> 8.11.1
echo - AGP: 8.7.3 -^> 8.9.1
echo - Kotlin: 2.1.0
echo - Java: 17
echo.
echo =============================================
echo.

echo [1/8] Stopping Gradle daemons...
cd android
call gradlew --stop 2^>nul
cd ..
echo [OK]
echo.

echo [2/8] Cleaning build cache...
if exist android\build (rmdir /s /q android\build 2^>nul)
if exist android\app\build (rmdir /s /q android\app\build 2^>nul)
if exist build (rmdir /s /q build 2^>nul)
echo [OK]
echo.

echo [3/8] Flutter clean...
call flutter clean
echo.

echo [4/8] Deleting pubspec.lock...
if exist pubspec.lock (del /f /q pubspec.lock)
echo [OK]
echo.

echo [5/8] Flutter pub get...
call flutter pub get
echo.

echo [6/8] Downloading Gradle 8.11.1 (first time: ~200MB, be patient)...
echo This may take 5-10 minutes depending on internet speed...
cd android
call gradlew --version
cd ..
echo.

echo [7/8] Building APK (debug)...
call flutter build apk --debug
echo.

echo [8/8] Checking result...
if exist "build\app\outputs\flutter-apk\app-debug.apk" (
    echo.
    echo =============================================
    echo  BUILD SUCCESS!
    echo =============================================
    echo.
    echo APK Location:
    echo build\app\outputs\flutter-apk\app-debug.apk
    echo.
    echo File size:
    for %%A in ("build\app\outputs\flutter-apk\app-debug.apk") do echo %%~zA bytes
    echo.
    echo =============================================
    echo  PLUGIN STATUS
    echo =============================================
    echo [OK] image_picker: ^1.0.7
    echo [OK] google_fonts: ^6.1.0
    echo [OK] provider: ^6.1.2
    echo [OK] http: ^1.2.0
    echo [OK] shimmer: ^3.0.0
    echo [OK] intl: ^0.19.0
    echo [OK] flutter_svg: ^2.0.9
    echo.
    echo [DISABLED] speech_to_text - Gradle incompatible
    echo [DISABLED] google_maps_flutter - Kotlin conflict
    echo.
    echo =============================================
    echo  TEST APP
    echo =============================================
    echo.
    echo Option 1 - Run on device/emulator:
    echo   flutter run
    echo.
    echo Option 2 - Install APK manually:
    echo   adb install build\app\outputs\flutter-apk\app-debug.apk
    echo.
    echo =============================================
    echo.
) else (
    echo.
    echo =============================================
    echo  BUILD FAILED
    echo =============================================
    echo.
    echo Check errors above.
    echo.
    echo Common issues:
    echo - Gradle download timeout ^(run script again^)
    echo - Disk space full
    echo - Network connection interrupted
    echo.
)
pause
