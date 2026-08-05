@echo off
cls
echo =============================================
echo  FINAL FIX - Downgrade to Stable Versions
echo =============================================
echo.
echo Using:
echo - Gradle 8.10.2 (stable)
echo - AGP 8.7.3 (stable)  
echo - Kotlin 2.1.0 (compatible with plugins)
echo - Kotlin incremental = OFF (fix path issues)
echo.

echo [1/7] Stop all Gradle daemons...
cd android
call gradlew --stop 2>nul
cd ..
echo [OK]
echo.

echo [2/7] Delete ALL caches thoroughly...
if exist android\.gradle (rmdir /s /q android\.gradle 2>nul)
if exist android\.kotlin (rmdir /s /q android\.kotlin 2>nul)
if exist android\build (rmdir /s /q android\build 2>nul)
if exist android\app\build (rmdir /s /q android\app\build 2>nul)
if exist build (rmdir /s /q build 2>nul)
if exist .dart_tool (rmdir /s /q .dart_tool 2>nul)
echo [OK]
echo.

echo [3/7] Delete Gradle wrapper cache...
if exist "%USERPROFILE%\.gradle\wrapper\dists\gradle-8.12.1-all" (
    rmdir /s /q "%USERPROFILE%\.gradle\wrapper\dists\gradle-8.12.1-all" 2>nul
)
if exist "%USERPROFILE%\.gradle\caches\8.12.1" (
    rmdir /s /q "%USERPROFILE%\.gradle\caches\8.12.1" 2>nul
)
echo [OK]
echo.

echo [4/7] Flutter clean...
call flutter clean
echo.

echo [5/7] Flutter pub get...
call flutter pub get
echo.

echo [6/7] Gradle wrapper + clean (with new version)...
cd android
call gradlew wrapper --gradle-version=8.10.2 --distribution-type=all
call gradlew clean --no-daemon --refresh-dependencies
call gradlew --version
cd ..
echo.

echo [7/7] Build APK...
call flutter build apk --debug
echo.

if %ERRORLEVEL% EQU 0 (
    echo =============================================
    echo  BUILD SUCCESS!
    echo =============================================
    echo.
    echo APK: build\app\outputs\flutter-apk\app-debug.apk
    echo.
    echo Test: flutter run
) else (
    echo =============================================
    echo  BUILD FAILED - Check errors above
    echo =============================================
)
echo.
pause
