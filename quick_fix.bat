@echo off
cls
echo =========================================
echo  QUICK FIX - Gradle 8.10.2 + AGP 8.7.2
echo =========================================
echo.

echo [1] Menghapus semua cache...
if exist android\.gradle (rmdir /s /q android\.gradle)
if exist android\.kotlin (rmdir /s /q android\.kotlin)
if exist android\build (rmdir /s /q android\build)
if exist android\app\build (rmdir /s /q android\app\build)
if exist build (rmdir /s /q build)
if exist .dart_tool (rmdir /s /q .dart_tool)

echo [2] Flutter clean...
call flutter clean

echo [3] Menghapus lock files...
if exist android\buildscript-gradle.lockfile (del /f /q android\buildscript-gradle.lockfile)
if exist pubspec.lock (del /f /q pubspec.lock)

echo [4] Flutter pub get...
call flutter pub get

echo [5] Gradle wrapper validation...
cd android
call gradlew wrapper --gradle-version=8.10.2 --distribution-type=all
call gradlew clean --no-daemon --refresh-dependencies
cd ..

echo.
echo =========================================
echo  SELESAI! Sekarang coba:
echo  flutter run
echo =========================================
echo.
pause
