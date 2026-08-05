@echo off
cls
echo =============================================
echo  FINAL BUILD - All Issues Fixed
echo =============================================
echo.
echo Configuration:
echo - Kotlin: 2.0.20 (stable, Flutter recommended)
echo - speech_to_text: 6.3.0 (V2 embedding)
echo - google_maps_flutter: 2.5.3 (compatible)
echo.

echo [1/5] Stop daemons...
cd android
call gradlew --stop 2>nul
cd ..
echo [OK]
echo.

echo [2/5] Clean...
if exist android\build (rmdir /s /q android\build 2>nul)
if exist android\app\build (rmdir /s /q android\app\build 2>nul)
if exist build (rmdir /s /q build 2>nul)
echo [OK]
echo.

echo [3/5] Gradle clean...
cd android
call gradlew clean --no-daemon
cd ..
echo.

echo [4/5] Building APK...
call flutter build apk --debug
echo.

if %ERRORLEVEL% EQU 0 (
    echo =============================================
    echo  SUCCESS!
    echo =============================================
    echo.
    echo APK: build\app\outputs\flutter-apk\app-debug.apk
    echo.
    echo Now run: flutter run
) else (
    echo =============================================
    echo  FAILED - See errors above
    echo =============================================
)
echo.
pause
