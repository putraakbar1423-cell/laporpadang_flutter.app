@echo off
cls
echo =============================================
echo  FORCE GRADLE TO USE JAVA 17
echo =============================================
echo.

REM Find Java 17 installation
set "JAVA17_HOME="

if exist "C:\Program Files\Eclipse Adoptium\jdk-17.0.13.11-hotspot" (
    set "JAVA17_HOME=C:\Program Files\Eclipse Adoptium\jdk-17.0.13.11-hotspot"
) else if exist "C:\Program Files\Eclipse Adoptium\jdk-17.0.12.7-hotspot" (
    set "JAVA17_HOME=C:\Program Files\Eclipse Adoptium\jdk-17.0.12.7-hotspot"
) else if exist "C:\Program Files\Java\jdk-17" (
    set "JAVA17_HOME=C:\Program Files\Java\jdk-17"
) else if exist "C:\Program Files\Java\jdk-17.0.13" (
    set "JAVA17_HOME=C:\Program Files\Java\jdk-17.0.13"
) else if exist "C:\Program Files\Java\jdk-17.0.12" (
    set "JAVA17_HOME=C:\Program Files\Java\jdk-17.0.12"
) else (
    echo [ERROR] Java 17 tidak ditemukan!
    echo.
    echo Silakan install Java 17 dari:
    echo https://adoptium.net/temurin/releases/?version=17
    echo.
    pause
    exit /b 1
)

echo [FOUND] Java 17 at: %JAVA17_HOME%
echo.

REM Test Java 17
echo Testing Java 17...
"%JAVA17_HOME%\bin\java.exe" -version
echo.

REM Set JAVA_HOME for this session
set "JAVA_HOME=%JAVA17_HOME%"
set "PATH=%JAVA17_HOME%\bin;%PATH%"

echo [OK] JAVA_HOME set to: %JAVA_HOME%
echo.

REM Create gradle.properties with Java 17 path
echo Creating gradle.properties with Java 17 path...
cd android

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
echo org.gradle.java.home=%JAVA17_HOME%
) > gradle.properties

echo [OK] gradle.properties updated with Java 17 path
echo.

cd ..

echo =============================================
echo  Now running Flutter with Java 17
echo =============================================
echo.

REM Run Flutter clean and build
flutter clean
flutter pub get

cd android
call gradlew clean --no-daemon
cd ..

echo.
echo =============================================
echo  SELESAI!
echo =============================================
echo.
echo Sekarang coba:
echo   flutter run
echo atau
echo   flutter build apk --debug
echo.
pause
