# 🗺️ FITUR MAPS - LAPORPADANG

## OVERVIEW

Fitur Maps menambahkan kemampuan untuk:
1. **Pilih lokasi di peta** saat membuat laporan
2. **Lihat semua laporan** dalam tampilan peta
3. **GPS/Current location** untuk lokasi otomatis
4. **Navigate** ke lokasi laporan

---

## 🎯 TEKNOLOGI YANG DIGUNAKAN

### Flutter Map (OpenStreetMap)
- **Plugin:** `flutter_map: ^7.0.2`
- **Provider:** OpenStreetMap (OSM)
- **Lisensi:** FREE, Open Source
- **API Key:** TIDAK PERLU!
- **Offline:** Supported dengan caching

### Keunggulan vs Google Maps:
| Feature | Flutter Map | Google Maps |
|---------|-------------|-------------|
| API Key | ❌ Tidak perlu | ✅ Perlu |
| Biaya | ✅ Gratis selamanya | ⚠️ Berbayar setelah quota |
| Gradle Compatibility | ✅ Compatible | ❌ Konflik dengan Kotlin 2.1.0 |
| Setup | ✅ Simple | ⚠️ Complex |
| Offline | ✅ Supported | ⚠️ Limited |

---

## 📦 DEPENDENCIES

```yaml
# pubspec.yaml
dependencies:
  flutter_map: ^7.0.2          # Map widget & tiles
  latlong2: ^0.9.1             # LatLng coordinates
  geolocator: ^13.0.2          # GPS location
```

---

## 📂 FILE STRUCTURE

```
lib/
├── screens/
│   ├── map_picker_screen.dart      # NEW - Pilih lokasi di peta
│   ├── reports_map_screen.dart     # NEW - Lihat semua laporan
│   ├── create_report_screen.dart   # UPDATED - Enable map picker
│   └── home_screen.dart            # UPDATED - Add map menu
└── pubspec.yaml                    # UPDATED - Add dependencies
```

---

## 🎨 FITUR 1: MAP PICKER

**Location:** `lib/screens/map_picker_screen.dart`

### Fungsi:
User memilih lokasi kejadian saat membuat laporan baru.

### Features:
- ✅ Tap di peta untuk pilih lokasi
- ✅ GPS button untuk current location
- ✅ Shows latitude & longitude
- ✅ Move & zoom map
- ✅ Marker merah di lokasi terpilih

### Usage:
```dart
// Dari CreateReportScreen
Future<void> _pickLocation() async {
  final result = await Navigator.push<LatLng>(
    context,
    MaterialPageRoute(
      builder: (_) => MapPickerScreen(
        initialLocation: _pickedLocation,
      ),
    ),
  );
  
  if (result != null) {
    setState(() {
      _pickedLocation = result;
      _locationController.text = 
        '${result.latitude.toStringAsFixed(5)}, ${result.longitude.toStringAsFixed(5)}';
    });
  }
}
```

### UI Components:
1. **Map View** - Interactive OpenStreetMap
2. **Info Panel** - Shows coordinates
3. **GPS Button** - Get current location
4. **Check Button** - Confirm selection

### Permissions:
```xml
<!-- AndroidManifest.xml -->
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
```

---

## 🗺️ FITUR 2: REPORTS MAP VIEW

**Location:** `lib/screens/reports_map_screen.dart`

### Fungsi:
Menampilkan semua laporan dalam bentuk peta dengan marker.

### Features:
- ✅ Marker untuk setiap laporan
- ✅ Warna marker berdasarkan status
- ✅ Icon marker berdasarkan kategori
- ✅ Tap marker untuk lihat detail
- ✅ Navigate ke detail laporan
- ✅ Legend/keterangan warna

### Marker Colors:
| Status | Warna | Code |
|--------|-------|------|
| Pending | 🟡 Kuning | `AppColors.warning` |
| Process | 🔵 Biru | `AppColors.info` |
| Done | 🟢 Hijau | `AppColors.success` |
| Rejected | 🔴 Merah | `AppColors.error` |

### Marker Icons:
| Kategori | Icon |
|----------|------|
| Infrastruktur | 🏗️ `Icons.construction` |
| Kebersihan | 🗑️ `Icons.delete_outline` |
| Banjir | 💧 `Icons.water_drop` |
| Penerangan | 💡 `Icons.lightbulb_outline` |
| Lalu Lintas | 🚦 `Icons.traffic` |
| Fasilitas Umum | 🏢 `Icons.apartment` |
| Lainnya | ⚠️ `Icons.report_problem` |

### UI Components:
1. **Map View** - Shows all reports
2. **Stats Card** - Total reports with location
3. **Report Card** - Selected report details
4. **Legend Button** - Color explanation

---

## 🔧 IMPLEMENTATION GUIDE

### Step 1: Install Dependencies
```batch
# Run this:
INSTALL_MAPS.bat

# Or manually:
flutter clean
flutter pub get
```

### Step 2: Permissions
Already added in `AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.INTERNET" />
```

### Step 3: Build APK
```batch
BUILD_DI_C.bat
```

### Step 4: Install to Phone
```batch
RUN_KE_HP.bat
```

---

## 🧪 TESTING

### Test 1: Map Picker
```
1. Open app
2. Tap "Buat Laporan"
3. Fill form
4. Scroll to "Lokasi Kejadian"
5. Tap "Pilih di Peta"
6. Map opens ✓
7. Tap GPS button (bottom right)
8. Grant location permission
9. Map moves to current location ✓
10. Tap on map to pick location
11. Tap "Pilih" (top right)
12. Location saved ✓
```

### Test 2: Reports Map View
```
1. Open app
2. Tap "Peta Laporan" button
3. Map opens with markers ✓
4. See colored markers ✓
5. Tap a marker
6. Report card appears ✓
7. Tap "Lihat Detail"
8. Detail screen opens ✓
```

### Test 3: GPS Current Location
```
1. Open Map Picker
2. Deny location permission
3. Tap GPS button
4. See error message ✓
5. Open Settings > Apps > LaporPadang > Permissions
6. Grant Location permission
7. Back to app
8. Tap GPS button again
9. Current location shown ✓
```

---

## 📊 DATA FLOW

### Create Report with Location:

```
User taps "Pilih di Peta"
    ↓
MapPickerScreen opens
    ↓
User grants location permission
    ↓
User taps GPS button
    ↓
Geolocator.getCurrentPosition()
    ↓
Map moves to current location
    ↓
User taps on map (or keeps current)
    ↓
LatLng saved: (-0.947083, 100.417419)
    ↓
User taps "Pilih"
    ↓
Navigator.pop(context, selectedLocation)
    ↓
CreateReportScreen receives LatLng
    ↓
_pickedLocation = result
    ↓
Submit report dengan latitude & longitude
    ↓
API POST /reports:
{
  "title": "...",
  "latitude": -0.947083,
  "longitude": 100.417419
}
    ↓
Database saves coordinates
    ↓
Report appears on Reports Map View ✓
```

---

## 🔐 PERMISSIONS

### Location Permission Flow:

```
App requests location
    ↓
Android shows dialog:
┌─────────────────────────────┐
│ Allow LaporPadang to access │
│ this device's location?     │
│                             │
│  [While using app]          │
│  [Only this time]           │
│  [Don't allow]              │
└─────────────────────────────┘
    ↓
User selects option
    ↓
Permission granted/denied
    ↓
App handles result
```

### Permission States:
1. **Not determined** - First time, show dialog
2. **Granted** - Can access location
3. **Denied** - User denied, can request again
4. **Denied forever** - User denied permanently, must change in Settings

### Handle Permissions:
```dart
LocationPermission permission = await Geolocator.checkPermission();

if (permission == LocationPermission.denied) {
  permission = await Geolocator.requestPermission();
}

if (permission == LocationPermission.deniedForever) {
  // Show message to open Settings
  await Geolocator.openLocationSettings();
}
```

---

## 🎨 CUSTOMIZATION

### Change Map Style:
```dart
// Use different tile provider
TileLayer(
  // OpenStreetMap (default)
  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
  
  // OR Mapbox
  // urlTemplate: 'https://api.mapbox.com/styles/v1/{id}/tiles/{z}/{x}/{y}?access_token={token}',
  
  // OR CartoDB
  // urlTemplate: 'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}.png',
),
```

### Change Marker Style:
```dart
Marker(
  point: location,
  width: 60,  // Size
  height: 60,
  child: Icon(
    Icons.location_on,
    size: 50,
    color: Colors.red,  // Change color
  ),
),
```

### Change Initial Location:
```dart
// Default: Padang city center
static const LatLng _padangCenter = LatLng(-0.947083, 100.417419);

// Change to other location:
static const LatLng _myLocation = LatLng(-0.950000, 100.420000);
```

---

## 🐛 TROUBLESHOOTING

### Q1: Map blank/white screen?
**A:** Check internet connection. Tiles downloaded from OpenStreetMap.

**Fix:**
1. Enable WiFi/Mobile data
2. Reload app
3. Wait for tiles to load

---

### Q2: GPS button tidak jalan?
**A:** Location services disabled.

**Fix:**
1. Open Settings
2. Location
3. Enable "Use location"
4. Back to app
5. Try GPS button again

---

### Q3: Permission denied?
**A:** User denied location permission.

**Fix:**
1. Open Settings
2. Apps
3. LaporPadang
4. Permissions
5. Location → "Allow only while using the app"
6. Back to app

---

### Q4: Markers tidak muncul di map?
**A:** Reports tidak punya koordinat.

**Check:**
```bash
# Database
php artisan tinker
>>> App\Models\Report::whereNotNull('latitude')->count();

# Expected: > 0
# If 0: Create new reports with location
```

---

### Q5: Build error after adding maps?
**A:** Dependency conflict atau cache issue.

**Fix:**
```bash
flutter clean
flutter pub get
flutter pub upgrade
BUILD_DI_C.bat
```

---

### Q6: "MissingPluginException"?
**A:** Plugin not registered.

**Fix:**
```bash
flutter clean
flutter pub get
# Rebuild APK
BUILD_DI_C.bat
RUN_KE_HP.bat
```

---

## 📈 PERFORMANCE

### Optimize Map Loading:
```dart
MapOptions(
  minZoom: 5.0,   // Prevent too far zoom out
  maxZoom: 18.0,  // Prevent too close zoom in
  initialZoom: 13.0,
)
```

### Cache Tiles (Offline):
```dart
TileLayer(
  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
  tileProvider: NetworkTileProvider(),
  maxNativeZoom: 19,
  maxZoom: 19,
  // Tiles cached automatically by flutter_map
)
```

### Reduce Marker Count:
```dart
// Only show reports in viewport
final visibleReports = reports.where((r) {
  return isInBounds(r.latitude, r.longitude);
}).toList();
```

---

## 🚀 FUTURE ENHANCEMENTS

### Planned Features:
- [ ] Cluster markers when many reports close together
- [ ] Filter map by category/status
- [ ] Search location by address
- [ ] Direction/navigation to report location
- [ ] Draw radius circle around location
- [ ] Export map as image
- [ ] Heatmap for report density
- [ ] Offline map download

---

## 📚 RESOURCES

### Documentation:
- Flutter Map: https://docs.fleaflet.dev/
- Geolocator: https://pub.dev/packages/geolocator
- OpenStreetMap: https://www.openstreetmap.org/

### Tutorials:
- Flutter Map Quick Start: https://docs.fleaflet.dev/getting-started/installation
- OSM Tile Usage Policy: https://operations.osmfoundation.org/policies/tiles/

---

## ✅ CHECKLIST

Before deploying:
- [ ] Dependencies installed: `flutter pub get`
- [ ] Permissions added to AndroidManifest.xml
- [ ] Map picker works correctly
- [ ] Reports map view shows markers
- [ ] GPS current location works
- [ ] Tap marker shows report details
- [ ] Navigate to detail screen works
- [ ] Location saves to database
- [ ] API returns latitude/longitude
- [ ] Images display correctly

---

## 🎉 SUMMARY

**Features Added:**
- ✅ Map Picker - Pilih lokasi di peta
- ✅ Reports Map View - Lihat semua laporan
- ✅ GPS Current Location - Lokasi otomatis
- ✅ Marker Colors - Status visual
- ✅ Marker Icons - Kategori visual
- ✅ Report Details - Tap to view

**Technology:**
- ✅ Flutter Map (OpenStreetMap)
- ✅ Geolocator (GPS)
- ✅ LatLng (Coordinates)

**Benefits:**
- ✅ FREE - No API key needed
- ✅ Compatible - Works with current Gradle
- ✅ Offline - Tiles cached automatically
- ✅ Fast - Lightweight implementation

**Files Created:**
- ✅ `map_picker_screen.dart` - 250+ lines
- ✅ `reports_map_screen.dart` - 450+ lines
- ✅ `INSTALL_MAPS.bat` - Installation script
- ✅ `FITUR_MAPS.md` - This documentation

**Ready to use!** 🗺️
