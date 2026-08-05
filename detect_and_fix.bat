@echo off
cls
echo =============================================
echo  DETECT JAVA 17 AND FIX GRADLE
echo =============================================
echo.

REM Step 1: Detect Java 17
echo [STEP 1] Detecting Java 17 installation...
echo.

set "JAVA17_HOME="
set "FOUND=0"

REM Check common paths
if exist "C:\Program Files\Eclipse Adoptium\jdk-17.0.13.11-hotspot" (
    set "JAVA17_HOME=C:\Program Files\Eclipse Adoptium\jdk-17.0.13.11-hotspot"
    set "FOUND=1"
)
if exist "C:\Program Files\Eclipse Adoptium\jdk-17.0.12.7-hotspot" (
    set "JAVA17_HOME=C:\Program Files\Eclipse Adoptium\jdk-17.0.12.7-hotspot"
    set "FOUND=1"
)
if exist "C:\Program Files\Eclipse Adoptium\jdk-17.0.11.9-hotspot" (
    set "JAVA17_HOME=C:\Program Files\Eclipse Adoptium\jdk-17.0.11.9-hotspot"
    set "FOUND=1"
)
if exist "C:\Program Files\Java\jdk-17" (
    set "JAVA17_HOME=C:\Program Files\Java\jdk-17"
    set "FOUND=1"
)
if exist "C:\Program Files\Java\jdk-17.0.13" (
    set "JAVA17_HOME=C:\Program Files\Java\jdk-17.0.13"
    set "FOUND=1"
)
if exist "C:\Program Files\Java\jdk-17.0.12" (
    set "JAVA17_HOME=C:\Program Files\Java\jdk-17.0.12"
    set "FOUND=1"
)
if exist "C:\Program Files\Java\jdk-17.0.11" (
    set "JAVA17_HOME=C:\Program Files\Java\jdk-17.0.11"
    set "FOUND=1"
)

if "%FOUND%"=="0" (
    echo [ERROR] Java 17 TIDAK DITEMUKAN!
    echo.
    echo =============================================
    echo  ANDA HARUS INSTALL JAVA 17 DULU!
    echo =============================================
    echo.
    echo 1. Download Java 17 dari:
    echo    https://adoptium.net/temurin/releases/?version=17
    echo.
    echo 2. Atau direct link:
    echo    https://github.com/adoptium/temurin17-binaries/releases/download/jdk-17.0.13%%2B11/OpenJDK17U-jdk_x64_windows_hotspot_17.0.13_11.msi
    echo.
    echo 3. Install (Next → Next → Install)
    echo.
    echo 4. Jalankan script ini lagi setelah install
    echo.
    echo =============================================
    pause
    exit /b 1
)

echo [OK] Java 17 ditemukan di:
echo %JAVA17_HOME%
echo.

REM Step 2: Test Java 17
echo [STEP 2] Testing Java 17...
echo.
"%JAVA17_HOME%\bin\java.exe" -version
echo.

REM Step 3: Update gradle.properties with Java 17 path
echo [STEP 3] Updating gradle.properties...
echo.

cd android

REM Backup old gradle.properties
if exist gradle.properties (
    copy gradle.properties gradle.properties.backup >nul
    echo [OK] Backup created: gradle.properties.backup
)

REM Write new gradle.properties with Java 17 path
REM Use forward slashes and escape backslashes
set "JAVA17_PATH_ESCAPED=%JAVA17_HOME:\=\\%"

(
echo org.gradle.jvmargs=-Xmx4G -XX:MaxMetaspaceSize=2G -XX:+HeapDumpOnOutOfMemoryError -Dfile.encoding=UTF-8
echo android.useAndroidX=true
echo android.enableJetifier=true
echo kotlin.code.style=official
echo org.gradle.parallel=true
echo org.gradle.caching=true
echo android.defaults.buildfeatures.buildconfig=true
echo android.nonTransitiveRClass=false
echo android.nonFinalResIds=false
echo org.gradle.java.home=%JAVA17_PATH_ESCAPED%
) > gradle.properties

echo [OK] gradle.properties updated with Java 17
echo.
type gradle.properties
echo.

cd ..

REM Step 4: Set environment for current session
echo [STEP 4] Setting environment for this session...
set "JAVA_HOME=%JAVA17_HOME%"
set "PATH=%JAVA17_HOME%\bin;%PATH%"
echo [OK] JAVA_HOME=%JAVA_HOME%
echo.

REM Step 5: Clean everything
echo [STEP 5] Cleaning caches...
echo.

if exist android\.gradle (rmdir /s /q android\.gradle)
if exist android\.kotlin (rmdir /s /q android\.kotlin)
if exist android\build (rmdir /s /q android\build)
if exist android\app\build (rmdir /s /q android\app\build)
if exist build (rmdir /s /q build)
if exist .dart_tool (rmdir /s /q .dart_tool)

echo [OK] Cache cleaned
echo.

REM Step 6: Flutter clean & pub get
echo [STEP 6] Flutter clean and pub get...
echo.
call flutter clean
call flutter pub get
echo.

REM Step 7: Gradle clean with Java 17
echo [STEP 7] Gradle clean with Java 17...
echo.
cd android
call gradlew clean --no-daemon
cd ..
echo.

echo =============================================
echo  SELESAI!
echo =============================================
echo.
echo Java 17 path telah ditambahkan ke gradle.properties
echo Gradle sekarang akan menggunakan Java 17
echo.
echo Sekarang coba:
echo   flutter run
echo.
echo Atau build APK:
echo   flutter build apk --debug
echo.
echo =============================================
pause
