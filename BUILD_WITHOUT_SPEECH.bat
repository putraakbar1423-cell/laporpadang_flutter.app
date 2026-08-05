@echo off
cls
echo =============================================
echo  BUILD WITHOUT SPEECH_TO_TEXT
echo =============================================
echo.
echo speech_to_text plugin DISABLED (incompatible)
echo Anda bisa gunakan alternative nanti jika perlu
echo.

echo [1/6] Stop daemons...
cd android
call gradlew --stop 2>nul
cd ..
echo [OK]
echo.

echo [2/6] Delete build cache...
if exist android\build (rmdir /s /q android\build 2>nul)
if exist android\app\build (rmdir /s /q android\app\build 2>nul)
if exist build (rmdir /s /q build 2>nul)
if exist .dart_tool (rmdir /s /q .dart_tool 2>nul)
echo [OK]
echo.

echo [3/6] Flutter clean...
call flutter clean
echo.

echo [4/6] Delete pubspec.lock...
if exist pubspec.lock (del /f /q pubspec.lock)
echo [OK]
echo.

echo [5/6] Flutter pub get...
call flutter pub get
echo.

echo [6/6] Build APK...
call flutter build apk --debug
echo.

if exist "build\app\outputs\flutter-apk\app-debug.apk" (
    echo =============================================
    echo  BUILD SUCCESS!
    echo =============================================
    echo.
    echo APK: build\app\outputs\flutter-apk\app-debug.apk
    echo.
    echo Plugins aktif:
    echo - image_picker: OK
    echo - google_maps_flutter: OK
    echo - speech_to_text: DISABLED
    echo.
    echo Test: flutter run
) else (
    echo =============================================
    echo  BUILD FAILED
    echo =============================================
)
echo.
pause
