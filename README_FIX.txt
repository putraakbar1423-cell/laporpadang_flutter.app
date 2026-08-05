╔══════════════════════════════════════════════════════════════════╗
║                    FIX GRADLE - QUICK GUIDE                      ║
╚══════════════════════════════════════════════════════════════════╝

MASALAH: Java 1.8 terdeteksi, butuh Java 17 untuk AGP 8.7+

════════════════════════════════════════════════════════════════════

LANGKAH CEPAT:

1. DOWNLOAD JAVA 17
   https://adoptium.net/temurin/releases/?version=17
   Pilih: Windows x64, JDK, .msi

2. INSTALL (Next → Next → Install)

3. SET ENVIRONMENT (Run PowerShell as Admin):
   cd d:\latihan_flutter\padang\laporpadang1
   .\set_java17_permanent.ps1

4. RESTART TERMINAL (tutup & buka baru)

5. VERIFIKASI:
   java -version
   (Harus menunjukkan: "17.0.x")

6. FIX GRADLE:
   cd d:\latihan_flutter\padang\laporpadang1
   .\quick_fix.bat

7. TEST RUN:
   flutter run

════════════════════════════════════════════════════════════════════

PANDUAN LENGKAP: Buka START_HERE.md

════════════════════════════════════════════════════════════════════

FILE HELPER:
- START_HERE.md              → Panduan step-by-step lengkap
- install_java17.md          → Detail install Java 17
- set_java17_permanent.ps1   → Auto set Java 17 (as Admin)
- check_requirements.bat     → Cek requirements
- quick_fix.bat              → Fix Gradle otomatis
- GRADLE_UPDATE_SUMMARY.md   → Dokumentasi teknis

════════════════════════════════════════════════════════════════════

JIKA ERROR:
1. Pastikan Java 17 terinstall: java -version
2. Cek requirements: .\check_requirements.bat
3. Baca troubleshooting di: GRADLE_FIX_GUIDE.md

════════════════════════════════════════════════════════════════════
