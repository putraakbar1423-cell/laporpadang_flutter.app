@echo off
cls
echo =============================================
echo  BUILD WITH KOTLIN 2.3.0 + NEW DSL
echo =============================================
echo.

echo [1/3] Cleaning...
if exist android\build (rmdir /s /q android\build 2>nul)
if exist android\app\build (rmdir /s /q android\app\build 2>nul)
if exist build (rmdir /s /q build 2>nul)
echo [OK]
echo.

echo [2/3] Gradle clean...
cd android
call gradlew clean --no-daemon
cd ..
echo.

echo [3/3] Building APK...
call flutter build apk --debug
echo.

echo =============================================
if %ERRORLEVEL% EQU 0 (
    echo  BUILD SUCCESS!
    echo =============================================
    echo.
    echo APK location:
    echo build\app\outputs\flutter-apk\app-debug.apk
    echo.
    echo Test with:
    echo   flutter run
) else (
    echo  BUILD FAILED!
    echo =============================================
    echo.
    echo Check error above.
)
echo.
pause
