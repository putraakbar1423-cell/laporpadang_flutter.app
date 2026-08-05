@echo off
cls
echo =============================================
echo  SET JAVA 17 PATH MANUAL
echo =============================================
echo.

echo Masukkan PATH lengkap ke folder Java 17 Anda.
echo.
echo Contoh:
echo   C:\Program Files\Java\jdk-17.0.9
echo   C:\Program Files\Eclipse Adoptium\jdk-17.0.13.11-hotspot
echo   C:\Java\jdk-17
echo.

set /p "JAVA17_PATH=Masukkan path Java 17: "

if not exist "%JAVA17_PATH%" (
    echo.
    echo [ERROR] Path tidak ditemukan: %JAVA17_PATH%
    echo.
    echo Coba cari dengan command:
    echo   dir "C:\Program Files\Java" /s /b ^| findstr jdk
    echo.
    pause
    exit /b 1
)

if not exist "%JAVA17_PATH%\bin\java.exe" (
    echo.
    echo [ERROR] java.exe tidak ditemukan di: %JAVA17_PATH%\bin\
    echo Path yang Anda masukkan mungkin salah.
    echo.
    pause
    exit /b 1
)

echo.
echo [FOUND] Java ditemukan di: %JAVA17_PATH%
echo.

echo Testing Java version...
"%JAVA17_PATH%\bin\java.exe" -version
echo.

echo Updating gradle.properties...
cd android

REM Backup
if exist gradle.properties (
    copy gradle.properties gradle.properties.backup >nul
    echo [OK] Backup created
)

REM Escape backslashes
set "ESCAPED_PATH=%JAVA17_PATH:\=\\%"

REM Write gradle.properties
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
echo org.gradle.java.home=%ESCAPED_PATH%
) > gradle.properties

echo [OK] gradle.properties updated!
echo.
echo Path yang diset:
echo org.gradle.java.home=%ESCAPED_PATH%
echo.

cd ..

echo Cleaning caches...
if exist android\.gradle (rmdir /s /q android\.gradle)
if exist android\build (rmdir /s /q android\build)
if exist build (rmdir /s /q build)

echo.
echo Running Flutter clean...
call flutter clean
call flutter pub get

echo.
echo =============================================
echo  SELESAI!
echo =============================================
echo.
echo Sekarang coba:
echo   flutter run
echo.
pause
