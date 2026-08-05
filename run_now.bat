@echo off
cls
echo =============================================
echo  GRADLE SUDAH DI-SET KE JAVA 17
echo =============================================
echo.
echo Java 17 path yang digunakan:
echo C:\Users\840 G6\AppData\Local\Programs\Eclipse Adoptium\jdk-17.0.19.10-hotspot
echo.

echo [STEP 1/5] Cleaning Gradle cache...
if exist android\.gradle (rmdir /s /q android\.gradle)
if exist android\.kotlin (rmdir /s /q android\.kotlin)
if exist android\build (rmdir /s /q android\build)
if exist android\app\build (rmdir /s /q android\app\build)
if exist build (rmdir /s /q build)
if exist .dart_tool (rmdir /s /q .dart_tool)
echo [OK] Cache cleaned
echo.

echo [STEP 2/5] Flutter clean...
call flutter clean
echo.

echo [STEP 3/5] Flutter pub get...
call flutter pub get
echo.

echo [STEP 4/5] Gradle clean with Java 17...
cd android
call gradlew clean --no-daemon
echo.

echo [STEP 5/5] Verifying Gradle is using Java 17...
call gradlew --version
cd ..
echo.

echo =============================================
echo  SELESAI!
echo =============================================
echo.
echo Gradle sekarang menggunakan Java 17.
echo.
echo Test dengan salah satu command ini:
echo.
echo   flutter run
echo   flutter build apk --debug
echo.
pause
