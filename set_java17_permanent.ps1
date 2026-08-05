# =============================================
# AUTO SET JAVA 17 PERMANENT (Run as Admin)
# =============================================

Write-Host ""
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host " AUTO SET JAVA 17 ENVIRONMENT VARIABLES" -ForegroundColor Yellow
Write-Host " (PERMANENT - System Wide)" -ForegroundColor Yellow
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host ""

# Check if running as Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host "[ERROR] Script ini harus dijalankan sebagai Administrator!" -ForegroundColor Red
    Write-Host ""
    Write-Host "Cara menjalankan:" -ForegroundColor Yellow
    Write-Host "1. Klik kanan Start menu" -ForegroundColor White
    Write-Host "2. Pilih 'Windows PowerShell (Admin)'" -ForegroundColor White
    Write-Host "3. Jalankan command:" -ForegroundColor White
    Write-Host "   cd d:\latihan_flutter\padang\laporpadang1" -ForegroundColor Cyan
    Write-Host "   .\set_java17_permanent.ps1" -ForegroundColor Cyan
    Write-Host ""
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host "Mencari instalasi Java 17..." -ForegroundColor White
Write-Host ""

$JAVA17_PATH = $null

# Check common Java 17 installation paths
$possiblePaths = @(
    "C:\Program Files\Eclipse Adoptium\jdk-17.0.13.11-hotspot",
    "C:\Program Files\Eclipse Adoptium\jdk-17.0.12.7-hotspot",
    "C:\Program Files\Eclipse Adoptium\jdk-17.0.11.9-hotspot",
    "C:\Program Files\Java\jdk-17",
    "C:\Program Files\Java\jdk-17.0.13",
    "C:\Program Files\Java\jdk-17.0.12",
    "C:\Program Files\Java\jdk-17.0.11"
)

foreach ($path in $possiblePaths) {
    if (Test-Path $path) {
        $JAVA17_PATH = $path
        Write-Host "[FOUND] Java 17 at: $JAVA17_PATH" -ForegroundColor Green
        break
    }
}

if (-not $JAVA17_PATH) {
    Write-Host "[NOT FOUND] Java 17 tidak ditemukan di lokasi default!" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Silakan install Java 17 terlebih dahulu:" -ForegroundColor White
    Write-Host "https://adoptium.net/temurin/releases/?version=17" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Atau masukkan path manual:" -ForegroundColor White
    $JAVA17_PATH = Read-Host "Enter Java 17 path (contoh: C:\Program Files\Java\jdk-17)"
}

if (-not (Test-Path $JAVA17_PATH)) {
    Write-Host "[ERROR] Path tidak ditemukan: $JAVA17_PATH" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host ""
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host " Setting JAVA_HOME (PERMANENT)" -ForegroundColor Yellow
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host "Path: $JAVA17_PATH" -ForegroundColor White
Write-Host ""

# Set JAVA_HOME
[System.Environment]::SetEnvironmentVariable("JAVA_HOME", $JAVA17_PATH, [System.EnvironmentVariableTarget]::Machine)
Write-Host "[OK] JAVA_HOME set to: $JAVA17_PATH" -ForegroundColor Green

# Update PATH
$currentPath = [System.Environment]::GetEnvironmentVariable("Path", [System.EnvironmentVariableTarget]::Machine)
$javaBinPath = "$JAVA17_PATH\bin"

if ($currentPath -notlike "*$javaBinPath*") {
    # Remove old Java paths if any
    $pathArray = $currentPath -split ';'
    $cleanedPath = ($pathArray | Where-Object { 
        $_ -notlike "*\Java\jdk-*\bin" -and 
        $_ -notlike "*\Eclipse Adoptium\jdk-*\bin" -and
        $_ -ne ""
    }) -join ';'
    
    # Add new Java 17 path at the beginning
    $newPath = "$javaBinPath;$cleanedPath"
    [System.Environment]::SetEnvironmentVariable("Path", $newPath, [System.EnvironmentVariableTarget]::Machine)
    Write-Host "[OK] Java 17 bin added to PATH (at priority)" -ForegroundColor Green
} else {
    Write-Host "[OK] Java 17 bin already in PATH" -ForegroundColor Green
}

Write-Host ""
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host " Verifikasi" -ForegroundColor Yellow
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host ""

# Test Java version
Write-Host "Testing Java version..." -ForegroundColor White
& "$JAVA17_PATH\bin\java.exe" -version

Write-Host ""
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host " SELESAI!" -ForegroundColor Green
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "PENTING:" -ForegroundColor Yellow
Write-Host "1. Tutup SEMUA terminal/PowerShell windows" -ForegroundColor White
Write-Host "2. Tutup Android Studio / VS Code (jika buka)" -ForegroundColor White
Write-Host "3. Buka terminal BARU" -ForegroundColor White
Write-Host "4. Verifikasi dengan: java -version" -ForegroundColor White
Write-Host "5. Lanjutkan dengan: quick_fix.bat" -ForegroundColor White
Write-Host ""
Write-Host "Environment variables sudah di-set PERMANENT!" -ForegroundColor Green
Write-Host ""

Read-Host "Press Enter to exit"
