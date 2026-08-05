@echo off
cls
echo =============================================
echo  FIX PLUGIN VERSIONS - Downgrade to Stable
echo =============================================
echo.
echo Downgrading problematic plugins:
echo - speech_to_text: 6.6.0 -^> 6.3.0 (stable)
echo - google_maps_flutter: 2.7.0 -^> 2.5.3 (stable)
echo.

echo [1/8] Stop Gradle daemons...
cd android
call gradlew --stop 2>nul
cd ..
echo [OK]
echo.

echo [2/8] Delete plugin cache...
rmdir /s /q "%LOCALAPPDATA%\Pub\Cache\hosted\pub.dev\speech_to_text-6.6.2" 2>nul
rmdir /s /q "%LOCALAPPDATA%\Pub\Cache\hosted\pub.dev\speech_to_text-6.6.0" 2>nul
rmdir /s /q "%LOCALAPPDATA%\Pub\Cache\hosted\pub.dev\google_maps_flutter-2.7.0" 2>nul
rmdir /s /q "%LOCALAPPDATA%\Pub\Cache\hosted\pub.dev\google_maps_flutter_android-2.19.10" 2>nul
echo [OK]
echo.

echo [3/8] Delete build cache...
if exist android\.gradle (rmdir /s /q android\.gradle 2>nul)
if exist android\build (rmdir /s /q android\build 2>nul)
if exist android\app\build (rmdir /s /q android\app\build 2>nul)
if exist build (rmdir /s /q build 2>nul)
if exist .dart_tool (rmdir /s /q .dart_tool 2>nul)
echo [OK]
echo.

echo [4/8] Flutter clean...
call flutter clean
echo.

echo [5/8] Delete pubspec.lock...
if exist pubspec.lock (del /f /q pubspec.lock)
echo [OK]
echo.

echo [6/8] Flutter pub get (download stable versions)...
call flutter pub get
echo.

echo [7/8] Gradle clean...
cd android
call gradlew clean --no-daemon
cd ..
echo.

echo [8/8] Build APK...
call flutter build apk --debug
echo.

if %ERRORLEVEL% EQU 0 (
    echo =============================================
    echo  BUILD SUCCESS!
    echo =============================================
    echo.
    echo Plugin versions:
    echo - speech_to_text: 6.3.0 (compatible)
    echo - google_maps_flutter: 2.5.3 (compatible)
    echo.
    echo APK: build\app\outputs\flutter-apk\app-debug.apk
    echo.
    echo Test: flutter run
) else (
    echo =============================================
    echo  BUILD FAILED
    echo =============================================
    echo Check errors above
)
echo.
pause
