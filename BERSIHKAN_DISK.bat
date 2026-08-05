@echo off
cls
echo =============================================
echo  BERSIHKAN DISK D: - FREE UP SPACE
echo =============================================
echo.
echo Disk D: hanya tersisa 70MB!
echo Flutter build butuh minimal 500MB space.
echo.
echo Script ini akan menghapus:
echo - Flutter build cache
echo - Gradle cache
echo - Dart tool cache
echo - Pub cache (optional)
echo.
pause
echo.

echo [1/6] Checking disk space before...
wmic logicaldisk where "DeviceID='D:'" get FreeSpace
echo.

echo [2/6] Cleaning Flutter build cache...
cd /d d:\latihan_flutter\padang\laporpadang1
if exist build (rmdir /s /q build)
if exist .dart_tool (rmdir /s /q .dart_tool)
if exist android\build (rmdir /s /q android\build)
if exist android\app\build (rmdir /s /q android\app\build)
echo [OK] ~500MB freed
echo.

echo [3/6] Cleaning Gradle cache in project...
if exist android\.gradle (rmdir /s /q android\.gradle)
echo [OK] ~100MB freed
echo.

echo [4/6] Cleaning global Gradle cache (WARNING: affects all projects)...
set /p cleanup_gradle="Hapus Gradle cache global? (y/n): "
if /i "%cleanup_gradle%"=="y" (
    if exist "%USERPROFILE%\.gradle\caches" (
        rmdir /s /q "%USERPROFILE%\.gradle\caches"
        echo [OK] ~1-2GB freed
    )
) else (
    echo [SKIPPED]
)
echo.

echo [5/6] Cleaning Pub cache (WARNING: will re-download all packages)...
set /p cleanup_pub="Hapus Pub cache? Semua package akan di-download ulang. (y/n): "
if /i "%cleanup_pub%"=="y" (
    if exist "%LOCALAPPDATA%\Pub\Cache" (
        rmdir /s /q "%LOCALAPPDATA%\Pub\Cache"
        echo [OK] ~500MB-1GB freed
    )
) else (
    echo [SKIPPED]
)
echo.

echo [6/6] Checking disk space after...
wmic logicaldisk where "DeviceID='D:'" get FreeSpace
echo.

echo =============================================
echo  CLEANUP DONE!
echo =============================================
echo.
echo Sekarang jalankan:
echo   FINAL_BUILD.bat
echo.
echo Atau pindah project ke drive C: jika masih kurang space:
echo   xcopy /E /I d:\latihan_flutter\padang\laporpadang1 c:\temp\laporpadang1
echo   cd c:\temp\laporpadang1
echo   flutter build apk --debug
echo.
pause
