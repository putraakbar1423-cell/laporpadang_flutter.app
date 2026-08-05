@echo off
cls
echo =============================================
echo  FIX KOTLIN + AGP VERSION
echo =============================================
echo.
echo Upgrading to:
echo - AGP 8.9.2 (dari 8.7.2)
echo - Kotlin 2.3.0 (dari 2.1.0)
echo - Gradle 8.12.1 (dari 8.10.2)
echo.

echo [STEP 1/8] Stopping Gradle daemons...
cd android
call gradlew --stop
cd ..
echo.

echo [STEP 2/8] Deleting ALL cache...
if exist android\.gradle (rmdir /s /q android\.gradle 2>nul)
if exist android\.kotlin (rmdir /s /q android\.kotlin 2>nul)
if exist android\build (rmdir /s /q android\build 2>nul)
if exist android\app\.cxx (rmdir /s /q android\app\.cxx 2>nul)
if exist android\app\build (rmdir /s /q android\app\build 2>nul)
if exist build (rmdir /s /q build 2>nul)
if exist .dart_tool (rmdir /s /q .dart_tool 2>nul)
if exist %USERPROFILE%\.gradle\caches\transforms-* (
    rmdir /s /q %USERPROFILE%\.gradle\caches\transforms-* 2>nul
)
echo [OK] Cache deleted
echo.

echo [STEP 3/8] Deleting Gradle wrapper cache...
if exist %USERPROFILE%\.gradle\wrapper\dists\gradle-8.10.2-all (
    rmdir /s /q %USERPROFILE%\.gradle\wrapper\dists\gradle-8.10.2-all 2>nul
)
echo [OK]
echo.

echo [STEP 4/8] Flutter clean...
call flutter clean
echo.

echo [STEP 5/8] Deleting pub cache for problematic plugins...
rmdir /s /q "%LOCALAPPDATA%\Pub\Cache\hosted\pub.dev\speech_to_text-6.6.2" 2>nul
rmdir /s /q "%LOCALAPPDATA%\Pub\Cache\hosted\pub.dev\google_maps_flutter_android-2.19.10" 2>nul
echo [OK]
echo.

echo [STEP 6/8] Flutter pub get (re-download plugins)...
call flutter pub get
echo.

echo [STEP 7/8] Download Gradle 8.12.1 and clean...
echo (This will take 3-5 minutes first time)
cd android
call gradlew wrapper --gradle-version=8.12.1 --distribution-type=all
call gradlew clean --no-daemon --refresh-dependencies
echo.
call gradlew --version
cd ..
echo.

echo [STEP 8/8] Test build...
call flutter build apk --debug
echo.

echo =============================================
echo  SELESAI!
echo =============================================
echo.
echo Jika berhasil, test:
echo   flutter run
echo.
pause
