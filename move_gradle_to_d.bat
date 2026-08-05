@echo off
cls
echo =============================================
echo  MOVE GRADLE CACHE TO DRIVE D:\
echo =============================================
echo.

echo Ini akan memindahkan Gradle cache dari:
echo   C:\Users\840 G6\.gradle
echo Ke:
echo   D:\gradle_cache
echo.

set /p "CONFIRM=Lanjutkan? (Y/N): "
if /i not "%CONFIRM%"=="Y" (
    echo Dibatalkan.
    pause
    exit /b
)

echo.
echo [STEP 1/4] Creating D:\gradle_cache...
if not exist "D:\gradle_cache" (
    mkdir "D:\gradle_cache"
    echo [OK] Created
) else (
    echo [OK] Already exists
)
echo.

echo [STEP 2/4] Stopping Gradle daemons...
cd android
call gradlew --stop 2>nul
cd ..
echo [OK]
echo.

echo [STEP 3/4] Deleting old cache in C:\...
if exist "%USERPROFILE%\.gradle" (
    rmdir /s /q "%USERPROFILE%\.gradle" 2>nul
    echo [OK] Deleted
) else (
    echo [SKIP] Not found
)
echo.

echo [STEP 4/4] Setting GRADLE_USER_HOME environment variable...
setx GRADLE_USER_HOME "D:\gradle_cache"
set GRADLE_USER_HOME=D:\gradle_cache
echo [OK] Set to D:\gradle_cache
echo.

echo =============================================
echo  SELESAI!
echo =============================================
echo.
echo Gradle sekarang akan menggunakan D:\gradle_cache
echo.
echo PENTING:
echo 1. TUTUP SEMUA TERMINAL/CMD/POWERSHELL
echo 2. BUKA TERMINAL BARU
echo 3. Verifikasi dengan: echo %%GRADLE_USER_HOME%%
echo 4. Lanjutkan dengan: .\fix_kotlin_error.bat
echo.
pause
