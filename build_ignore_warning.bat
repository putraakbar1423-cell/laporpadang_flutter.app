@echo off
cls
echo =============================================
echo  BUILD - Ignore Flutter Kotlin Warning
echo =============================================
echo.
echo CATATAN:
echo Flutter warning "newer version of Kotlin" adalah
echo FALSE POSITIVE untuk plugin downgrade case.
echo.
echo Yang penting: BUILD SUCCESS, bukan warning!
echo.

echo [1/4] Clean...
if exist android\build (rmdir /s /q android\build 2>nul)
if exist android\app\build (rmdir /s /q android\app\build 2>nul)
if exist build (rmdir /s /q build 2>nul)
echo [OK]
echo.

echo [2/4] Gradle clean...
cd android
call gradlew clean --no-daemon
cd ..
echo.

echo [3/4] Build APK (ignore warning)...
call flutter build apk --debug
echo.

echo [4/4] Checking result...
if exist "build\app\outputs\flutter-apk\app-debug.apk" (
    echo.
    echo =============================================
    echo  BUILD SUCCESS! APK CREATED!
    echo =============================================
    echo.
    echo WARNING tentang Kotlin version bisa DIABAIKAN.
    echo Ini terjadi karena kita downgrade plugin.
    echo.
    echo APK location:
    echo build\app\outputs\flutter-apk\app-debug.apk
    echo.
    echo File size:
    for %%A in ("build\app\outputs\flutter-apk\app-debug.apk") do echo %%~zA bytes
    echo.
    echo Test sekarang:
    echo   flutter run
    echo.
) else (
    echo.
    echo =============================================
    echo  BUILD FAILED!
    echo =============================================
    echo.
    echo APK tidak terbuat. Ada error sebelum warning.
    echo Scroll up untuk lihat error merah.
    echo.
)
pause
