@echo off
cls
echo =============================================
echo  DISK CLEANUP - FREE UP SPACE
echo =============================================
echo.

echo Checking disk space...
echo.
wmic logicaldisk where "DeviceID='C:'" get FreeSpace,Size /format:list
echo.

echo =============================================
echo  CLEANING GRADLE CACHE (SAFE TO DELETE)
echo =============================================
echo.

echo [1/7] Gradle cache folder...
if exist "%USERPROFILE%\.gradle\caches" (
    echo Deleting: %USERPROFILE%\.gradle\caches
    rmdir /s /q "%USERPROFILE%\.gradle\caches" 2>nul
    echo [OK] Deleted
) else (
    echo [SKIP] Not found
)
echo.

echo [2/7] Gradle wrapper downloads...
if exist "%USERPROFILE%\.gradle\wrapper\dists" (
    echo Deleting: %USERPROFILE%\.gradle\wrapper\dists
    rmdir /s /q "%USERPROFILE%\.gradle\wrapper\dists" 2>nul
    echo [OK] Deleted
) else (
    echo [SKIP] Not found
)
echo.

echo [3/7] Flutter build cache...
if exist "%LOCALAPPDATA%\Pub\Cache" (
    echo Cleaning pub cache (keeping packages.json)...
    cd /d "%LOCALAPPDATA%\Pub\Cache\hosted\pub.dev"
    for /d %%i in (*) do (
        echo Deleting: %%i
        rmdir /s /q "%%i" 2>nul
    )
    cd /d "%~dp0"
    echo [OK] Cleaned
) else (
    echo [SKIP] Not found
)
echo.

echo [4/7] Project build folders...
if exist "build" (
    rmdir /s /q build 2>nul
    echo [OK] Deleted build
)
if exist "android\build" (
    rmdir /s /q android\build 2>nul
    echo [OK] Deleted android\build
)
if exist ".dart_tool" (
    rmdir /s /q .dart_tool 2>nul
    echo [OK] Deleted .dart_tool
)
echo.

echo [5/7] Windows Temp files...
del /q /f /s "%TEMP%\*" 2>nul
for /d %%i in ("%TEMP%\*") do rmdir /s /q "%%i" 2>nul
echo [OK] Cleaned temp
echo.

echo [6/7] Android build cache...
if exist "%USERPROFILE%\.android\build-cache" (
    rmdir /s /q "%USERPROFILE%\.android\build-cache" 2>nul
    echo [OK] Deleted
) else (
    echo [SKIP] Not found
)
echo.

echo [7/7] Android AVD cache (if any)...
if exist "%USERPROFILE%\.android\avd" (
    echo Found AVD, skipping (contains emulator data)
) else (
    echo [SKIP] Not found
)
echo.

echo =============================================
echo  CHECKING DISK SPACE AFTER CLEANUP
echo =============================================
echo.
wmic logicaldisk where "DeviceID='C:'" get FreeSpace,Size /format:list
echo.

echo =============================================
echo  CLEANUP SELESAI!
echo =============================================
echo.
echo Jika masih kurang space, pertimbangkan:
echo 1. Pindahkan Gradle cache ke drive D:\
echo 2. Bersihkan Windows dengan Disk Cleanup
echo 3. Uninstall program yang tidak terpakai
echo.
echo Setelah ada space cukup, jalankan:
echo   .\fix_kotlin_error.bat
echo.
pause
