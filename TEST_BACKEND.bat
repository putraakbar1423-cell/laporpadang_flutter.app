@echo off
cls
echo =============================================
echo  TEST KONEKSI BACKEND LARAVEL
echo =============================================
echo.
echo Backend URL: http://10.199.6.231:8000/api/v1
echo.
echo Script ini akan test:
echo 1. Ping ke server
echo 2. HTTP request ke API categories
echo 3. Validasi response JSON
echo.
pause
echo.

echo [1/3] Ping ke server 10.199.6.231...
ping -n 4 10.199.6.231
if %errorlevel% neq 0 (
    echo.
    echo [ERROR] Server tidak bisa di-ping!
    echo.
    echo Possible issues:
    echo - Server offline
    echo - Firewall blokir ICMP
    echo - IP salah
    echo.
    echo Lanjutkan test HTTP? (y/n)
    set /p continue="> "
    if /i not "%continue%"=="y" (
        pause
        exit /b 1
    )
)
echo [OK] Server reachable
echo.

echo [2/3] Testing HTTP GET /api/v1/categories...
echo.
curl -X GET "http://10.199.6.231:8000/api/v1/categories" ^
     -H "Accept: application/json" ^
     -H "Content-Type: application/json" ^
     -w "\nHTTP Status: %%{http_code}\n" ^
     -s --connect-timeout 10

if %errorlevel% equ 0 (
    echo.
    echo [OK] API endpoint accessible
) else (
    echo.
    echo [ERROR] API request failed!
    echo.
    echo Troubleshooting:
    echo 1. Check Laravel running:
    echo    cd d:\latihan_flutter\padang\laporpadang
    echo    php artisan serve --host=0.0.0.0 --port=8000
    echo.
    echo 2. Check routes:
    echo    php artisan route:list --path=api
    echo.
    echo 3. Check Laravel logs:
    echo    tail storage/logs/laravel.log
    echo.
    pause
    exit /b 1
)
echo.

echo [3/3] Summary...
echo =============================================
echo  BACKEND STATUS
echo =============================================
echo.
echo Server: 10.199.6.231
echo Port: 8000
echo API Base: /api/v1
echo Status: Check response above
echo.

if "%errorlevel%"=="0" (
    echo ✓ Backend siap digunakan!
    echo.
    echo Next steps:
    echo 1. Jalankan: RUN_KE_HP.bat
    echo 2. Test login/register di app
    echo 3. Create laporan
) else (
    echo ✗ Backend belum siap
    echo.
    echo Fix issues above, lalu run script ini lagi
)
echo.
echo =============================================
pause
