@echo off
cls
echo =============================================
echo  AUTO SET JAVA 17 ENVIRONMENT VARIABLES
echo =============================================
echo.

echo Mencari instalasi Java 17...
echo.

set "JAVA17_PATH="

REM Check common Java 17 installation paths
if exist "C:\Program Files\Eclipse Adoptium\jdk-17.0.13.11-hotspot" (
    set "JAVA17_PATH=C:\Program Files\Eclipse Adoptium\jdk-17.0.13.11-hotspot"
    echo [FOUND] Eclipse Adoptium at: %JAVA17_PATH%
) else if exist "C:\Program Files\Java\jdk-17" (
    set "JAVA17_PATH=C:\Program Files\Java\jdk-17"
    echo [FOUND] Oracle JDK at: %JAVA17_PATH%
) else if exist "C:\Program Files\Java\jdk-17.0.13" (
    set "JAVA17_PATH=C:\Program Files\Java\jdk-17.0.13"
    echo [FOUND] Oracle JDK at: %JAVA17_PATH%
) else (
    echo [NOT FOUND] Java 17 tidak ditemukan di lokasi default!
    echo.
    echo Silakan install Java 17 terlebih dahulu:
    echo https://adoptium.net/temurin/releases/?version=17
    echo.
    echo Atau masukkan path manual:
    set /p "JAVA17_PATH=Enter Java 17 path (contoh: C:\Program Files\Java\jdk-17): "
)

if not defined JAVA17_PATH (
    echo [ERROR] Path Java 17 tidak valid!
    pause
    exit /b 1
)

if not exist "%JAVA17_PATH%" (
    echo [ERROR] Path tidak ditemukan: %JAVA17_PATH%
    pause
    exit /b 1
)

echo.
echo =============================================
echo Setting JAVA_HOME to: %JAVA17_PATH%
echo =============================================
echo.

REM Set for current session
set "JAVA_HOME=%JAVA17_PATH%"
set "PATH=%JAVA17_PATH%\bin;%PATH%"

echo [OK] Environment variables set untuk session ini.
echo.

echo Verifikasi Java version:
echo -------------------------------------------
"%JAVA17_PATH%\bin\java.exe" -version
echo.

echo =============================================
echo.
echo CATATAN PENTING:
echo - Setting ini HANYA berlaku untuk window ini
echo - Untuk permanent, jalankan PowerShell sebagai Admin:
echo.
echo   1. Klik kanan Start menu
echo   2. Pilih "Windows PowerShell (Admin)"
echo   3. Jalankan command:
echo.
echo   [System.Environment]::SetEnvironmentVariable("JAVA_HOME", "%JAVA17_PATH%", "Machine")
echo.
echo Atau set manual via System Properties:
echo   Win+R ^> sysdm.cpl ^> Advanced ^> Environment Variables
echo.
echo =============================================
echo.
echo Sekarang lanjutkan dengan: quick_fix.bat
echo.
pause
