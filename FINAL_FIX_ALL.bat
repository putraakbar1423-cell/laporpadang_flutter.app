@echo off
cls
echo =============================================
echo  FINAL FIX - Force Delete Plugin Cache
echo =============================================
echo.

echo [1] Stop EVERYTHING...
taskkill /F /IM dart.exe 2>nul
taskkill /F /IM java.exe 2>nul
timeout /t 2 /nobreak >nul
cd android
call gradlew --stop 2>nul
cd ..
echo [OK]
echo.

echo [2] FORCE DELETE problematic plugin cache...
echo Deleting speech_to_text 6.6.x...
rmdir /s /q "%LOCALAPPDATA%\Pub\Cache\hosted\pub.dev\speech_to_text-6.6.2" 2>nul
rmdir /s /q "%LOCALAPPDATA%\Pub\Cache\hosted\pub.dev\speech_to_text-6.6.1" 2>nul
rmdir /s /q "%LOCALAPPDATA%\Pub\Cache\hosted\pub.dev\speech_to_text-6.6.0" 2>nul

echo Deleting google_maps 2.7.x + 2.19.x...
rmdir /s /q "%LOCALAPPDATA%\Pub\Cache\hosted\pub.dev\google_maps_flutter-2.7.0" 2>nul
rmdir /s /q "%LOCALAPPDATA%\Pub\Cache\hosted\pub.dev\google_maps_flutter_android-2.19.10" 2>nul
rmdir /s /q "%LOCALAPPDATA%\Pub\Cache\hosted\pub.dev\google_maps_flutter_android-2.19.9" 2>nul
echo [OK]
echo.

echo [3] Delete ALL build folders...
if exist android\.gradle (rmdir /s /q android\.gradle 2>nul)
if exist android\.kotlin (rmdir /s /q android\.kotlin 2>nul)
if exist android\build (rmdir /s /q android\build 2>nul)
if exist android\app\build (rmdir /s /q android\app\build 2>nul)
if exist build (rmdir /s /q build 2>nul)
if exist .dart_tool (rmdir /s /q .dart_tool 2>nul)
echo [OK]
echo.

echo [4] Flutter clean...
call flutter clean
echo.

echo [5] Delete lock file...
if exist pubspec.lock (del /f /q pubspec.lock)
echo [OK]
echo.

echo [6] Flutter pub cache clean...
call flutter pub cache clean --force
echo.

echo [7] Flutter pub get (download correct versions)...
call flutter pub get
echo.

echo [8] Verify downloaded versions...
echo.
echo Checking pubspec.lock for correct versions:
type pubspec.lock | findstr /C:"speech_to_text" /C:"google_maps_flutter"
echo.
echo Expected: speech_to_text 6.3.x and google_maps_flutter 2.5.x
echo.
pause

echo [9] Gradle clean...
cd android
call gradlew clean --no-daemon --refresh-dependencies
cd ..
echo.

echo [10] Build APK...
call flutter build apk --debug --verbose
echo.

if exist "build\app\outputs\flutter-apk\app-debug.apk" (
    echo =============================================
    echo  SUCCESS!
    echo =============================================
    echo APK created successfully!
) else (
    echo =============================================
    echo  FAILED - Check errors
    echo =============================================
)
pause
