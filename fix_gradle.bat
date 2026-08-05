@echo off
echo ====================================
echo Membersihkan dan Memperbaiki Gradle
echo ====================================

echo.
echo [1/7] Menghapus cache Gradle...
if exist android\.gradle rmdir /s /q android\.gradle
if exist android\.kotlin rmdir /s /q android\.kotlin
if exist android\build rmdir /s /q android\build
if exist android\app\build rmdir /s /q android\app\build
if exist build rmdir /s /q build

echo.
echo [2/7] Menghapus Gradle wrapper cache...
if exist %USERPROFILE%\.gradle\wrapper rmdir /s /q %USERPROFILE%\.gradle\wrapper

echo.
echo [3/7] Menghapus cache Flutter...
flutter clean

echo.
echo [4/7] Menghapus file lock...
if exist android\buildscript-gradle.lockfile del /f /q android\buildscript-gradle.lockfile
if exist pubspec.lock del /f /q pubspec.lock

echo.
echo [5/7] Mendapatkan dependencies Flutter...
flutter pub get

echo.
echo [6/7] Invalidating Gradle cache...
cd android
call gradlew clean --no-daemon
cd ..

echo.
echo [7/7] Testing build...
flutter build apk --debug

echo.
echo ====================================
echo Selesai! Coba jalankan: flutter run
echo ====================================
pause
